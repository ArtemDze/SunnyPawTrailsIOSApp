#!/usr/bin/env ruby
# frozen_string_literal: true

require 'net/http'
require 'uri'
require 'json'
require 'jwt'
require 'openssl'
require 'digest'
require 'fileutils'

# App Store Connect API - App Preview Video Uploader для всіх геолокацій
# Основано на офіційній документації Apple App Store Connect API
class AppStoreConnectAPI
  BASE_URL = 'https://api.appstoreconnect.apple.com/v1'
  
  def initialize(key_id:, issuer_id:, private_key_path:)
    @key_id = key_id
    @issuer_id = issuer_id
    @private_key_path = private_key_path
    setup_auth
  end
  
  private
  
  def setup_auth
    puts "🔑 Налаштування автентифікації JWT..."
    
    # Перевіряємо існування ключа
    unless File.exist?(@private_key_path)
      raise "❌ AuthKey.p8 не знайдено: #{@private_key_path}\n💡 Перевірте шлях до файлу або наявність файлу"
    end
    
    # Читаємо приватний ключ
    private_key_content = File.read(@private_key_path)
    private_key = OpenSSL::PKey::EC.new(private_key_content)
    
    # Створюємо JWT токен
    headers = {
      'alg' => 'ES256',
      'kid' => @key_id,
      'typ' => 'JWT'
    }
    
    payload = {
      'iss' => @issuer_id,
      'iat' => Time.now.to_i,
      'exp' => Time.now.to_i + (20 * 60), # 20 хвилин
      'aud' => 'appstoreconnect-v1'
    }
    
    @token = JWT.encode(payload, private_key, 'ES256', headers)
    puts "✅ JWT токен створено успішно"
  end
  
  def make_request(method, path, body: nil, params: {})
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params) unless params.empty?
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    
    case method.upcase
    when 'GET'
      request = Net::HTTP::Get.new(uri)
    when 'POST'
      request = Net::HTTP::Post.new(uri)
      request.body = body.to_json if body
    when 'PATCH'
      request = Net::HTTP::Patch.new(uri)
      request.body = body.to_json if body
    when 'DELETE'
      request = Net::HTTP::Delete.new(uri)
    end
    
    request['Authorization'] = "Bearer #{@token}"
    request['Content-Type'] = 'application/json' if body
    
    response = http.request(request)
    
    unless response.code.start_with?('2')
      puts "❌ API помилка: #{response.code} #{response.message}"
      puts "Відповідь: #{response.body}" if response.body
      raise "API запит не вдався: #{response.code}"
    end
    
    (response.body.nil? || response.body.empty?) ? {} : JSON.parse(response.body)
  end
  
  public
  
  def find_app(bundle_id)
    puts "🔍 Пошук додатку з bundle ID: #{bundle_id}"
    
    response = make_request('GET', '/apps', params: { 'filter[bundleId]' => bundle_id })
    
    if response['data'] && !response['data'].empty?
      app = response['data'].first
      puts "✅ Знайдено додаток: #{app['attributes']['name']} (ID: #{app['id']})"
      app
    else
      puts "❌ Додаток з bundle ID #{bundle_id} не знайдено"
      nil
    end
  end
  
  def get_app_store_version(app_id, platform = 'IOS')
    puts "📱 Пошук версії додатку для платформи #{platform}"
    
    params = {
      'filter[platform]' => platform,
      'filter[appStoreState]' => 'PREPARE_FOR_SUBMISSION,READY_FOR_REVIEW,INVALID_BINARY,REJECTED,METADATA_REJECTED,DEVELOPER_REJECTED'
    }
    
    response = make_request('GET', "/apps/#{app_id}/appStoreVersions", params: params)
    
    if response['data'] && !response['data'].empty?
      version = response['data'].first
      puts "✅ Знайдено версію: #{version['attributes']['versionString']} (ID: #{version['id']})"
      version
    else
      puts "❌ Редагована версія не знайдена"
      nil
    end
  end
  
  def get_version_localization(version_id, locale)
    puts "🌍 Пошук локалізації #{locale}"
    
    params = { 'filter[locale]' => locale }
    response = make_request('GET', "/appStoreVersions/#{version_id}/appStoreVersionLocalizations", params: params)
    
    if response['data'] && !response['data'].empty?
      localization = response['data'].first
      puts "✅ Знайдено локалізацію #{locale} (ID: #{localization['id']})"
      localization
    else
      puts "❌ Локалізація #{locale} не знайдена"
      nil
    end
  end
  
  def get_or_create_preview_set(localization_id, preview_type = 'IPHONE_67')
    puts "🎬 Пошук/створення preview set для #{preview_type}"
    
    # Спочатку перевіряємо, чи існує
    params = { 'filter[previewType]' => preview_type }
    response = make_request('GET', "/appStoreVersionLocalizations/#{localization_id}/appPreviewSets", params: params)
    
    if response['data'] && !response['data'].empty?
      preview_set = response['data'].first
      puts "✅ Знайдено існуючий preview set (ID: #{preview_set['id']})"
      return preview_set
    end
    
    # Створюємо новий
    puts "📝 Створення нового preview set для #{preview_type}"
    payload = {
      'data' => {
        'type' => 'appPreviewSets',
        'attributes' => {
          'previewType' => preview_type
        },
        'relationships' => {
          'appStoreVersionLocalization' => {
            'data' => {
              'type' => 'appStoreVersionLocalizations',
              'id' => localization_id
            }
          }
        }
      }
    }
    
    response = make_request('POST', '/appPreviewSets', body: payload)
    preview_set = response['data']
    puts "✅ Створено preview set (ID: #{preview_set['id']})"
    preview_set
  end
  
  def delete_existing_previews(preview_set_id)
    puts "🗑️ Видалення існуючих app preview"
    
    response = make_request('GET', "/appPreviewSets/#{preview_set_id}/appPreviews")
    
    response['data']&.each do |preview|
      puts "   Видалення preview #{preview['id']}"
      make_request('DELETE', "/appPreviews/#{preview['id']}")
    end
  end

  def check_media_manager_status(preview_set_id)
    puts "   📱 Перевірка статусу в Media Manager..."
    
    begin
      # Отримуємо всі app previews в наборі
      response = make_request('GET', "/appPreviewSets/#{preview_set_id}/appPreviews")
      
      if response['data'] && !response['data'].empty?
        preview = response['data'].first
        
        # Перевіряємо різні поля які можуть вказувати на стан обробки
        attributes = preview['attributes']
        
        puts "   📊 Media Manager статус:"
        puts "      • Файл: #{attributes['fileName']}"
        
        if attributes['mimeType']
          puts "      • MIME тип: #{attributes['mimeType']}"
        end
        
        if attributes['videoUrl']
          puts "      • 🎬 Відео URL: Доступний"
        else
          puts "      • 🎬 Відео URL: Обробляється..."
        end
        
        if attributes['previewImage'] && attributes['previewImage']['url']
          puts "      • 🖼️ Thumbnail: Готовий"
        else
          puts "      • 🖼️ Thumbnail: Створюється..."
        end
        
        # Визначаємо загальний статус готовності
        is_ready = attributes['videoUrl'] && 
                   attributes['previewImage'] && 
                   attributes['previewImage']['url']
        
        {
          ready: is_ready,
          has_video_url: !!attributes['videoUrl'],
          has_thumbnail: !!(attributes['previewImage'] && attributes['previewImage']['url']),
          attributes: attributes
        }
      else
        puts "   ⚠️ App preview не знайдено в наборі"
        { ready: false, error: "Preview not found" }
      end
      
    rescue => e
      puts "   ⚠️ Помилка перевірки Media Manager: #{e.message}"
      { ready: false, error: e.message }
    end
  end
  
  def upload_app_preview(preview_set_id, video_path)
    unless File.exist?(video_path)
      raise "Відео файл не знайдено: #{video_path}"
    end
    
    file_size = File.size(video_path)
    file_name = File.basename(video_path)
    puts "📤 Завантаження app preview: #{file_name} (#{(file_size / 1024.0 / 1024.0).round(1)} MB)"
    
    # Крок 1: Створюємо резервацію
    puts "   1️⃣ Створення резервації..."
    reservation_payload = {
      'data' => {
        'type' => 'appPreviews',
        'attributes' => {
          'fileName' => file_name,
          'fileSize' => file_size
        },
        'relationships' => {
          'appPreviewSet' => {
            'data' => {
              'type' => 'appPreviewSets',
              'id' => preview_set_id
            }
          }
        }
      }
    }
    
    response = make_request('POST', '/appPreviews', body: reservation_payload)
    preview_data = response['data']
    preview_id = preview_data['id']
    upload_operations = preview_data['attributes']['uploadOperations']
    
    puts "   ✅ Резервацію створено (ID: #{preview_id})"
    puts "   📋 Операцій завантаження: #{upload_operations.length}"
    
    # Крок 2: Завантажуємо файл
    puts "   2️⃣ Завантаження файлу..."
    File.open(video_path, 'rb') do |file|
      upload_operations.each_with_index do |operation, index|
        puts "      Частина #{index + 1}/#{upload_operations.length}"
        
        # Читаємо частину файлу
        file.seek(operation['offset'])
        chunk = file.read(operation['length'])
        
        # Завантажуємо частину
        upload_file_chunk(operation, chunk)
      end
    end
    
    # Крок 3: Підтверджуємо завантаження
    puts "   3️⃣ Підтвердження завантаження..."
    
    # Обчислюємо MD5 checksum
    md5_hash = Digest::MD5.file(video_path).hexdigest
    
    commit_payload = {
      'data' => {
        'type' => 'appPreviews',
        'id' => preview_id,
        'attributes' => {
          'uploaded' => true,
          'sourceFileChecksum' => md5_hash
        }
      }
    }
    
    make_request('PATCH', "/appPreviews/#{preview_id}", body: commit_payload)
    
    # Крок 4: Перевіряємо статус (розширене очікування)
    puts "   4️⃣ Перевірка статусу обробки..."
    puts "   ⏰ Це може зайняти кілька хвилин для великих відео..."
    
    max_attempts = 60  # 5 хвилин максимум
    attempt = 0
    last_state = nil
    start_time = Time.now
    
    loop do
      attempt += 1
      
      begin
        response = make_request('GET', "/appPreviews/#{preview_id}")
        preview_data = response['data']
        attributes = preview_data['attributes']
        
        # Перевіряємо стан доставки
        delivery_state = attributes['assetDeliveryState']
        state = delivery_state['state']
        
        # Показуємо прогрес тільки при зміні статусу
        if state != last_state
          elapsed = (Time.now - start_time).round(1)
          puts "   📊 [#{elapsed}s] Статус: #{state}"
          last_state = state
        end
        
        case state
        when 'COMPLETE'
          # Перевіряємо чи є помилки валідації
          if delivery_state['errors'] && !delivery_state['errors'].empty?
            puts "   ❌ Відео завантажено, але є помилки валідації:"
            delivery_state['errors'].each do |error|
              puts "      • #{error['code']}: #{error['description'] || error['code']}"
            end
            puts "   💡 Перевірте App Store Connect для деталей"
            return preview_data
          else
            elapsed = (Time.now - start_time).round(1)
            puts "   ✅ Відео успішно завантажено та пройшло валідацію! (#{elapsed}s)"
            puts "   🔄 Media Manager буде обробляти відео в фоні (thumbnail та оптимізація)"
            puts "   📱 Відео готове для використання в App Store Connect"
            
            return preview_data
          end
          
        when 'FAILED'
          errors = delivery_state['errors'] || []
          puts "   ❌ Помилка обробки відео:"
          if errors.empty?
            puts "      • Невідома помилка обробки"
          else
            errors.each do |error|
              puts "      • #{error['code']}: #{error['description'] || error['code']}"
            end
          end
          puts "   💡 Перевірте формат відео та вимоги Apple"
          return preview_data
          
        when 'AWAITING_UPLOAD', 'UPLOAD_COMPLETE'
          # Нормальні проміжні стани
          
        else
          # Інші стани - продовжуємо очікування
        end
        
        # Перевірка таймауту
        if attempt >= max_attempts
          elapsed = (Time.now - start_time).round(1)
          puts "   ⏰ Досягнуто ліміт очікування (#{elapsed}s)"
          puts "   🔄 Статус: #{state} - обробка все ще триває"
          puts "   💡 Перевірте App Store Connect через кілька хвилин"
          return preview_data
        end
        
        # Адаптивна затримка залежно від статусу
        sleep_time = case state
                    when 'UPLOAD_COMPLETE' then 10  # Довша затримка на початку обробки
                    when 'PROCESSING' then 15       # Максимальна затримка під час обробки
                    else 5                          # Стандартна затримка
                    end
        
        sleep sleep_time
        
      rescue => e
        puts "   ⚠️  Помилка перевірки статусу (спроба #{attempt}): #{e.message}"
        if attempt >= 3
          puts "   ❌ Неможливо перевірити статус обробки"
          return preview_data
        end
        sleep 5
      end
    end
    
    preview_data
  end
  
  public
  
  def wait_for_media_manager_processing(preview_set_id, start_time, remaining_attempts)
    puts "   🕐 Очікування Media Manager обробки..."
    puts "   💡 Це може зайняти 2-10 хвилин для створення оптимізованого відео та thumbnail"
    
    media_attempts = 0
    max_media_attempts = [remaining_attempts, 24].min  # максимум 2 хвилини додатково
    
    loop do
      media_attempts += 1
      elapsed = (Time.now - start_time).round(1)
      
      status = self.check_media_manager_status(preview_set_id)
      
      if status[:ready]
        puts "   ✅ Media Manager обробку завершено!"
        return true
      elsif status[:error]
        puts "   ⚠️ Помилка перевірки Media Manager, але відео може бути готове"
        return false
      else
        # Показуємо прогрес
        progress_details = []
        progress_details << "📹 відео" if status[:has_video_url]
        progress_details << "🖼️ thumbnail" if status[:has_thumbnail]
        
        if progress_details.empty?
          puts "   ⏳ [#{elapsed}s] Створюється відео та thumbnail..."
        else
          puts "   ⏳ [#{elapsed}s] Готово: #{progress_details.join(', ')}"
        end
      end
      
      if media_attempts >= max_media_attempts
        puts "   ⏰ Досягнуто ліміт очікування Media Manager"
        return false
      end
      
      # Більша затримка для Media Manager (він повільніший)
      sleep 10
    end
  end

  private
  
  def upload_file_chunk(operation, chunk)
    uri = URI(operation['url'])
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == 'https'
    
    request = case operation['method'].upcase
              when 'PUT'
                Net::HTTP::Put.new(uri)
              when 'POST'
                Net::HTTP::Post.new(uri)
              else
                raise "Непідтримуваний HTTP метод: #{operation['method']}"
              end
    
    # Обробляємо заголовки з операції
    # Apple API повертає заголовки у форматі {name: "Header-Name", value: "header-value"}
    if operation['requestHeaders']
      operation['requestHeaders'].each do |header|
        if header.is_a?(Hash) && header['name'] && header['value']
          # Новий формат з name/value полями
          request[header['name']] = header['value']
        elsif header.is_a?(Array) && header.length == 2
          # Альтернативний формат з масивом [name, value]
          request[header[0]] = header[1]
        else
          # Старий формат з простими ключ-значення парами
          header.each do |key, value|
            request[key] = value
          end
        end
      end
    end
    
    request.body = chunk
    response = http.request(request)
    
    unless response.code.start_with?('2')
      raise "Помилка завантаження частини: #{response.code} #{response.message}"
    end
  end
end

# Функція для правильного визначення шляху до AuthKey.p8 (як у стандартному fastlane)
def resolve_auth_key_path(api_key_filepath)
  # Якщо шлях абсолютний - використовуємо як є
  return api_key_filepath if api_key_filepath.start_with?('/')
  
  # Якщо відносний - обчислюємо відносно кореневого каталогу проекту (як fastlane)
  File.expand_path(api_key_filepath, Dir.pwd.end_with?('/fastlane') ? '..' : '.')
end

# Нова функція для паралельного завантаження відео
def upload_all_localizations_parallel(bundle_id: nil, screenshots_path: './screenshots', max_threads: 4)
  require 'thread'
  
  begin
    puts "🌍 Паралельне завантаження app preview для всіх геолокацій"
    puts "🧵 Максимум потоків: #{max_threads}"
    puts "=" * 70
    
    # Конфігурація
    bundle_id ||= ENV['BASE_BUNDLE'] || 'com.michick'
    key_id = ENV['API_KEY_ID'] || 'H9JPTUGPWG'
    issuer_id = ENV['API_ISSUER_ID'] || '91fba85e-310f-44f3-a1d8-82003cd279e8'
    api_key_filepath = ENV['API_KEY_FILEPATH'] || 'fastlane/provision/AuthKey.p8'
    
    # Правильно обчислюємо шлях до AuthKey.p8
    private_key_path = resolve_auth_key_path(api_key_filepath)
    
    puts "🔧 Налаштування:"
    puts "   • Bundle ID: #{bundle_id}"
    puts "   • Key ID: #{key_id}"
    puts "   • Key Path: #{private_key_path}"
    puts "   • Working Dir: #{Dir.pwd}"
    
    # Перевіряємо налаштування
    unless File.exist?(private_key_path)
      puts "❌ AuthKey.p8 не знайдено: #{private_key_path}"
      return {
        success: [],
        failed: [],
        skipped: [],
        error: "AuthKey.p8 не знайдено: #{private_key_path}"
      }
    end
    
    puts "✅ AuthKey.p8 знайдено: #{private_key_path}"
    
    # Ініціалізуємо загальний API клієнт для отримання базової інформації
    api = AppStoreConnectAPI.new(
      key_id: key_id,
      issuer_id: issuer_id,
      private_key_path: private_key_path
    )
    
    # Знаходимо додаток
    app = api.find_app(bundle_id)
    unless app
      return {
        success: [],
        failed: [],
        skipped: [],
        error: "Додаток не знайдено з bundle_id: #{bundle_id}"
      }
    end
    
    # Отримуємо поточну версію
    version = api.get_app_store_version(app['id'])
    unless version
      return {
        success: [],
        failed: [],
        skipped: [],
        error: "Версія додатку не знайдена для редагування"
      }
    end
  
    # Отримуємо всі локалізації з папки screenshots
    locales_with_videos = Dir.glob("#{screenshots_path}/*")
                             .select { |f| File.directory?(f) }
                             .select { |f| Dir.glob("#{f}/*.mp4").any? }
                             .map { |f| File.basename(f) }
                             .sort
    
    puts "📁 Знайдено геолокацій з відео: #{locales_with_videos.count}"
    locales_with_videos.each { |locale| puts "   • #{locale}" }
    puts ""
    
    # Ініціалізуємо результати (thread-safe)
    results_mutex = Mutex.new
    results = {
      success: [],
      failed: [],
      skipped: []
    }
    
    # Створюємо черги завдань
    work_queue = Queue.new
    locales_with_videos.each { |locale| work_queue << locale }
    
    # Створюємо worker threads
    threads = []
    start_time = Time.now
    
    max_threads.times do |thread_id|
      threads << Thread.new do
        # Кожен thread має свій власний API клієнт
        thread_api = AppStoreConnectAPI.new(
          key_id: key_id,
          issuer_id: issuer_id,
          private_key_path: private_key_path
        )
        
        loop do
          locale = nil
          begin
            locale = work_queue.pop(true)  # non-blocking pop
          rescue ThreadError
            break  # черга порожня
          end
          
          puts "🧵 Thread-#{thread_id}: Обробка #{locale}"
          
          begin
            # Знаходимо відео файл
            video_files = Dir.glob("#{screenshots_path}/#{locale}/*.mp4")
            
            if video_files.empty?
              puts "🧵 Thread-#{thread_id}: ⏭️ Пропускаємо #{locale} - відео не знайдено"
              results_mutex.synchronize { results[:skipped] << locale }
              next
            end
            
            video_path = video_files.first
            puts "🧵 Thread-#{thread_id}: 🎬 #{locale} - #{File.basename(video_path)}"
            
            # Отримуємо локалізацію
            localization = thread_api.get_version_localization(version['id'], locale)
            
            if localization.nil?
              puts "🧵 Thread-#{thread_id}: ⚠️ #{locale} - локалізація не знайдена"
              results_mutex.synchronize { results[:skipped] << locale }
              next
            end
            
            # Отримуємо/створюємо preview set
            preview_set = thread_api.get_or_create_preview_set(localization['id'], 'IPHONE_67')
            
            # Завантажуємо app preview
            result = thread_api.upload_app_preview(preview_set['id'], video_path)
            
            if result
              puts "🧵 Thread-#{thread_id}: ✅ #{locale} - відео завантажено успішно!"
              results_mutex.synchronize { results[:success] << locale }
            else
              puts "🧵 Thread-#{thread_id}: ❌ #{locale} - помилка завантаження"
              results_mutex.synchronize { results[:failed] << locale }
            end
            
          rescue => e
            puts "🧵 Thread-#{thread_id}: ❌ #{locale} - помилка: #{e.message}"
            results_mutex.synchronize { results[:failed] << locale }
          end
        end
      end
    end
    
    # Чекаємо завершення всіх threads
    threads.each(&:join)
    
    total_elapsed = (Time.now - start_time).round(1)
    
    # Підсумок
    puts "\n" + "=" * 70
    puts "📊 ПІДСУМОК ПАРАЛЕЛЬНОГО ЗАВАНТАЖЕННЯ (#{total_elapsed}s)"
    puts "=" * 70
    puts "✅ Успішно: #{results[:success].count}"
    results[:success].sort.each { |locale| puts "   • #{locale}" }
    
    if results[:failed].any?
      puts "\n❌ Помилки: #{results[:failed].count}"
      results[:failed].sort.each { |locale| puts "   • #{locale}" }
    end
    
    if results[:skipped].any?
      puts "\n⏭️ Пропущено: #{results[:skipped].count}"
      results[:skipped].sort.each { |locale| puts "   • #{locale}" }
    end
    
    puts "\n🎉 Паралельне завантаження завершено!"
    puts "💡 Перевірте результати в App Store Connect"
    puts "⚡ Прискорення: #{max_threads}x потоків"
    
    results
    
  rescue => e
    puts "\n❌ Критична помилка в upload_all_localizations_parallel: #{e.message}"
    puts "📍 Stacktrace:"
    puts e.backtrace.join("\n")
    
    return {
      success: [],
      failed: [],
      skipped: [],
      error: "Критична помилка: #{e.message}"
    }
  end
end

# Нова функція для обробки всіх геолокацій (послідовно)
def upload_all_localizations(bundle_id: nil, screenshots_path: './screenshots')
  begin
    puts "🌍 Завантаження app preview для всіх геолокацій"
    puts "=" * 70
    
    # Конфігурація
    bundle_id ||= ENV['BASE_BUNDLE'] || 'com.michick'
    key_id = ENV['API_KEY_ID'] || 'H9JPTUGPWG'
    issuer_id = ENV['API_ISSUER_ID'] || '91fba85e-310f-44f3-a1d8-82003cd279e8'
    api_key_filepath = ENV['API_KEY_FILEPATH'] || 'fastlane/provision/AuthKey.p8'
    
    # Правильно обчислюємо шлях до AuthKey.p8
    private_key_path = resolve_auth_key_path(api_key_filepath)
    
    puts "🔧 Налаштування:"
    puts "   • Bundle ID: #{bundle_id}"
    puts "   • Key ID: #{key_id}"
    puts "   • Key Path: #{private_key_path}"
    puts "   • Working Dir: #{Dir.pwd}"
    
    # Перевіряємо налаштування
    unless File.exist?(private_key_path)
      puts "❌ AuthKey.p8 не знайдено: #{private_key_path}"
      puts "💡 Можливі причини:"
      puts "   • Файл не існує в #{private_key_path}"
      puts "   • Неправильно налаштована змінна API_KEY_FILEPATH"
      puts "   • Робочий каталог: #{Dir.pwd}"
      puts "   • Очікуваний файл: #{File.expand_path('fastlane/provision/AuthKey.p8')}"
      return {
        success: [],
        failed: [],
        skipped: [],
        error: "AuthKey.p8 не знайдено: #{private_key_path}"
      }
    end
    
    puts "✅ AuthKey.p8 знайдено: #{private_key_path}"
    
    # Ініціалізуємо API клієнт
    api = AppStoreConnectAPI.new(
      key_id: key_id,
      issuer_id: issuer_id,
      private_key_path: private_key_path
    )
    
    # Знаходимо додаток
    app = api.find_app(bundle_id)
    unless app
      return {
        success: [],
        failed: [],
        skipped: [],
        error: "Додаток не знайдено з bundle_id: #{bundle_id}"
      }
    end
    
    # Отримуємо поточну версію
    version = api.get_app_store_version(app['id'])
    unless version
      return {
        success: [],
        failed: [],
        skipped: [],
        error: "Версія додатку не знайдена для редагування"
      }
    end
  
    # Отримуємо всі локалізації з папки screenshots
    locales_with_videos = Dir.glob("#{screenshots_path}/*")
                             .select { |f| File.directory?(f) }
                             .select { |f| Dir.glob("#{f}/*.mp4").any? }
                             .map { |f| File.basename(f) }
                             .sort
    
    puts "📁 Знайдено геолокацій з відео: #{locales_with_videos.count}"
    locales_with_videos.each { |locale| puts "   • #{locale}" }
    puts ""
    
    results = {
      success: [],
      failed: [],
      skipped: []
    }
    
    locales_with_videos.each_with_index do |locale, index|
      puts "\n" + "=" * 50
      puts "📍 #{locale} (#{index + 1}/#{locales_with_videos.count})"
      puts "=" * 50
      
      begin
        # Знаходимо відео файл
        video_files = Dir.glob("#{screenshots_path}/#{locale}/*.mp4")
        
        if video_files.empty?
          puts "⏭️ Пропускаємо #{locale} - відео не знайдено"
          results[:skipped] << locale
          next
        end
        
        video_path = video_files.first
        puts "🎬 Відео: #{File.basename(video_path)}"
        
        # Отримуємо локалізацію
        localization = api.get_version_localization(version['id'], locale)
        
        if localization.nil?
          puts "⚠️ Локалізація #{locale} не знайдена в App Store Connect"
          puts "💡 Можливо потрібно спочатку створити локалізацію в metadata"
          results[:skipped] << locale
          next
        end
        
        # Отримуємо/створюємо preview set
        preview_set = api.get_or_create_preview_set(localization['id'], 'IPHONE_67')
        
        # НЕ видаляємо існуючі previews - це може видалити скріншоти!
        # Тільки завантажуємо відео
        
        # Завантажуємо app preview
        result = api.upload_app_preview(preview_set['id'], video_path)
        
        if result
          puts "✅ #{locale} - відео завантажено успішно!"
          results[:success] << locale
        else
          puts "❌ #{locale} - помилка завантаження"
          results[:failed] << locale
        end
        
      rescue => e
        puts "❌ #{locale} - помилка: #{e.message}"
        results[:failed] << locale
      end
      
      # Невелика пауза між локалізаціями
      sleep 2 unless index == locales_with_videos.count - 1
    end
    
    # Підсумок
    puts "\n" + "=" * 70
    puts "📊 ПІДСУМОК ЗАВАНТАЖЕННЯ"
    puts "=" * 70
    puts "✅ Успішно: #{results[:success].count}"
    results[:success].each { |locale| puts "   • #{locale}" }
    
    if results[:failed].any?
      puts "\n❌ Помилки: #{results[:failed].count}"
      results[:failed].each { |locale| puts "   • #{locale}" }
    end
    
    if results[:skipped].any?
      puts "\n⏭️ Пропущено: #{results[:skipped].count}"
      results[:skipped].each { |locale| puts "   • #{locale}" }
    end
    
    puts "\n🎉 Завантаження завершено!"
    puts "💡 Перевірте результати в App Store Connect"
    
    results
    
  rescue => e
    puts "\n❌ Критична помилка в upload_all_localizations: #{e.message}"
    puts "📍 Stacktrace:"
    puts e.backtrace.join("\n")
    
    return {
      success: [],
      failed: [],
      skipped: [],
      error: "Критична помилка: #{e.message}"
    }
  end
end

# Функція для завантаження одної конкретної локалізації (для fastlane)
def upload_single_localization(locale, bundle_id: nil, screenshots_path: './screenshots')
  begin
    puts "🎬 Завантаження app preview для #{locale}"
    puts "=" * 50
    
    # Конфігурація
    bundle_id ||= ENV['BASE_BUNDLE'] || 'com.michick'
    key_id = ENV['API_KEY_ID'] || 'H9JPTUGPWG'
    issuer_id = ENV['API_ISSUER_ID'] || '91fba85e-310f-44f3-a1d8-82003cd279e8'
    api_key_filepath = ENV['API_KEY_FILEPATH'] || 'fastlane/provision/AuthKey.p8'
    
    # Правильно обчислюємо шлях до AuthKey.p8
    private_key_path = resolve_auth_key_path(api_key_filepath)
    
    puts "🔧 Налаштування:"
    puts "   • Locale: #{locale}"
    puts "   • Bundle ID: #{bundle_id}"
    puts "   • Key Path: #{private_key_path}"
    
    # Перевіряємо налаштування
    unless File.exist?(private_key_path)
      puts "❌ AuthKey.p8 не знайдено: #{private_key_path}"
      puts "💡 Можливі причини:"
      puts "   • Файл не існує в #{private_key_path}"
      puts "   • Неправильно налаштована змінна API_KEY_FILEPATH"
      puts "   • Робочий каталог: #{Dir.pwd}"
      puts "   • Очікуваний файл: #{File.expand_path('fastlane/provision/AuthKey.p8')}"
      return false
    end
    
    puts "✅ AuthKey.p8 знайдено: #{private_key_path}"
    
    # Ініціалізуємо API клієнт
    api = AppStoreConnectAPI.new(
      key_id: key_id,
      issuer_id: issuer_id,
      private_key_path: private_key_path
    )
    
    # 1. Знаходимо додаток
    app = api.find_app(bundle_id)
    return false unless app
    
    # 2. Отримуємо поточну версію
    version = api.get_app_store_version(app['id'])
    return false unless version
    
    # 3. Перевіряємо наявність відео
    video_files = Dir.glob("#{screenshots_path}/#{locale}/*.mp4")
    
    if video_files.empty?
      puts "⏭️ Пропускаємо #{locale} - відео не знайдено"
      return true  # Не помилка, просто немає відео
    end
    
    video_path = video_files.first
    puts "🎬 Відео: #{File.basename(video_path)}"
    
    # 4. Отримуємо локалізацію
    localization = api.get_version_localization(version['id'], locale)
    
    if localization.nil?
      puts "⚠️ Локалізація #{locale} не знайдена в App Store Connect"
      puts "💡 Можливо потрібно спочатку створити локалізацію в metadata"
      return false
    end
    
    # 5. Отримуємо/створюємо preview set
    preview_set = api.get_or_create_preview_set(localization['id'], 'IPHONE_67')
    
    # 6. Завантажуємо app preview (НЕ видаляємо існуючі previews!)
    result = api.upload_app_preview(preview_set['id'], video_path)
    
    if result
      puts "✅ #{locale} - відео завантажено успішно!"
      return true
    else
      puts "❌ #{locale} - помилка завантаження"
      return false
    end
    
  rescue => e
    puts "❌ Критична помилка в upload_single_localization для #{locale}: #{e.message}"
    puts "📍 Stacktrace:" if ENV['DEBUG']
    puts e.backtrace.join("\n") if ENV['DEBUG']
    return false
  end
end

# Головна функція (для прямого виклику скрипта)
def main
  puts "🎬 App Store Connect Video Uploader"
  puts "=" * 50
  
  if ARGV.length > 0 && ARGV[0] != 'all'
    # Завантаження для конкретної локалізації
    locale = ARGV[0]
    puts "🎯 Завантаження для конкретної геолокації: #{locale}"
    success = upload_single_localization(locale)
    
    if success
      puts "\n🎉 Завантаження завершено успішно!"
      exit 0
    else
      puts "\n❌ Завантаження не вдалося"
      exit 1
    end
  else
    # Завантаження для всіх локалізацій
    puts "🌍 Завантаження для всіх геолокацій з відео"
    results = upload_all_localizations
    
    if results && results[:success] && results[:success].any?
      puts "\n🎉 Принаймні деякі відео завантажено успішно!"
      exit 0
    elsif results && results[:error]
      puts "\n❌ Критична помилка: #{results[:error]}"
      exit 1
    else
      puts "\n⚠️ Жодне відео не було завантажено"
      exit 1
    end
  end
end

# Запуск скрипта
if __FILE__ == $PROGRAM_NAME
  # Перевіряємо наявність JWT gem
  begin
    require 'jwt'
  rescue LoadError
    puts "❌ Потрібен gem 'jwt'. Встановіть його командою:"
    puts "   gem install jwt"
    puts "   або додайте в Gemfile: gem 'jwt'"
    exit 1
  end
  
  main
end 