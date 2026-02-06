namespace :import do
  desc "Import restaurant data from a JSON file. Usage: rails import:restaurant_data[path/to/file.json]"
  task :restaurant_data, [:file_path] => :environment do |_t, args|
    file_path = args[:file_path]
    abort "Usage: rails import:restaurant_data[path/to/file.json]" unless file_path

    unless File.exist?(file_path)
      abort "File not found: #{file_path}"
    end

    json_data = JSON.parse(File.read(file_path))
    service = RestaurantImportService.new(json_data)
    logs = service.call

    puts "\nImport Results:"
    puts "-" * 70

    logs.each do |log|
      status_icon = log[:status] == "success" ? "[OK]" : "[FAIL]"
      puts "#{status_icon} #{log[:restaurant]} > #{log[:menu]} > #{log[:menu_item]} ($#{log[:price]})"
      log[:errors].each { |e| puts "       Error: #{e}" } if log[:errors].any?
    end

    success_count = logs.count { |l| l[:status] == "success" }
    fail_count = logs.count { |l| l[:status] == "failed" }
    puts "-" * 70
    puts "Done. #{success_count} succeeded, #{fail_count} failed."
  end
end
