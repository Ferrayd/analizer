# app/services/data_parser.rb
require 'roo'
require 'date'

class DataParser
  def initialize(file_path)
    @file_path = file_path
  end

  def parse_and_store!
    xls = Roo::Excelx.new(@file_path)
    sheet = xls.sheet(0)
    @sheet = sheet

    @vote_date = extract_vote_date
    columns = identify_columns

    # Определим неделю для vote_date
    week_start = @vote_date.beginning_of_week(:monday)
    week_end = @vote_date.end_of_week(:sunday)

    # Временная структура для накопления
    region_records = {}

    # Предположим, что данные начинаются с определенной строки
    first_data_row_idx = [3, 4].map { |i| i }.min + 1  # следующая после заголовка
    last_row_idx = sheet.last_row

    (first_data_row_idx..last_row_idx).each do |row_idx|
      row = sheet.row(row_idx)
      
      region_code = extract_cell_value(row, columns[:region_code])
      region_name = extract_cell_value(row, columns[:region_name])
      record_date_str = extract_cell_value(row, columns[:record_date])
      ballot_value = extract_cell_value(row, columns[:ballot])
      numeric_value_str = extract_cell_value(row, columns[:numeric_value])

      next unless region_code && region_name

      # Parse date if есть
      record_date = parse_date(record_date_str)
      next unless record_date && in_working_week?(record_date)

      # Получаем или создаем Регион
      region = Region.find_or_create_by!(code: region_code) do |r|
        r.name = region_name
      end

      # Посчитываем
      loaded_count = numeric_value_str.to_i
      ballot_not_count = (ballot_value&.downcase == 'нет') ? 1 : 0
      numeric_value_count = loaded_count > 0 ? 1 : 0

      # Создаем DataRecord
      DataRecord.create!(
        region: region,
        upload: create_upload_record,
        record_date: record_date,
        loaded_count: loaded_count,
        ballot_not_count: ballot_not_count,
        numeric_value_count: numeric_value_count
      )
    end

    # Создаем или обновляем WeekData
    region_ids = Region.pluck(:id)
    region_ids.each do |region_id|
      region = Region.find(region_id)
      records = DataRecord.where(region: region, record_date: week_start..week_end)
      
      total_loaded = records.sum(:loaded_count)
      total_ballot_not = records.sum(:ballot_not_count)
      total_numeric = records.sum(:numeric_value_count)
      
      week_data = WeekData.find_or_initialize_by(region: region, start_of_week: week_start)
      week_data.update!(
        end_of_week: week_end,
        total_loaded_count: total_loaded,
        total_ballot_not_count: total_ballot_not,
        total_numeric_value_count: total_numeric
      )
    end
  end

  private

  def parse_date(date_str)
    return nil unless date_str
    if date_str.is_a?(Date)
      date_str
    else
      # Попытка распарсить
      begin
        Date.strptime(date_str, "%d.%m.%Y")
      rescue
        nil
      end
    end
  end

  def in_working_week?(date)
    date.monday? || date.tuesday? || date.wednesday? || date.thursday? || date.friday?
  end

  def create_upload_record
    Upload.create!(vote_date: @vote_date, processed_at: Time.current, file_name: File.basename(@file_path))
  end
  

  private

  def extract_vote_date
    # Предполагаем, что в первой или второй строке содержится нужная информация
    # Обычно строка вида: "Дата голосования: 04.09.2025"
    # Поиск строки

    @sheet.each_with_index do |row, idx|
      row.each do |cell|
        if cell && cell.to_s.match(/Дата голосования:\s*(\d{2}\.\d{2}\.\d{4})/)
          date_str = cell.to_s.match(/Дата голосования:\s*(\d{2}\.\d{2}\.\d{4})/)[1]
          return Date.strptime(date_str, "%d.%m.%Y")
        end
      end
    end
    nil # если не нашли
  end

  def identify_columns
    # Предполагается, что названия колонок в строках 4 или 5 (нумерация 0-based: index 3 или 4)
    # Нужно найти строки с заголовками
    headers_row_idx = nil
    headers = nil

    # Перебираем строки, ищем строку с ожидаемыми заголовками
    [3, 4].each do |row_idx|
      row = @sheet.row(row_idx)
      if row.any? { |cell| cell && cell.to_s.include?("Код субъекта выборов") }
        headers_row_idx = row_idx
        headers = row
        break
      end
    end
    # Если не нашли — возвращать ошибку
    unless headers
      raise "Заголовки не найдены в строках 4-5"
    end

    # Идентифицировать позиции колонок по их именам
    {
      region_code: headers.find_index { |cell| cell.to_s.include?("Код субъекта выборов") },
      region_name: headers.find_index { |cell| cell.to_s.downcase.include?("наименование региона") || cell.to_s.include?("название региона") },
      record_date: headers.find_index { |cell| cell && cell.to_s.match(/\d{2}\.\d{2}\.\d{4}/) },
      ballot: headers.find_index { |cell| cell && cell.to_s.include?("Наличие электронного бюллетеня") },
      numeric_value: headers.find_index { |cell| cell && cell.to_s.match(/\d+$/) } # или по условию
    }
  end

  def extract_cell_value(row, index)
    cell = row[index]
    return nil unless cell
    cell = cell.strip if cell.respond_to?(:strip)
    cell = cell.to_s.strip

    # Обработка объединенных ячеек
    # В roo объединенные ячейки — это отдельная особенность таблицы
    # Тем не менее, в большинстве случаев значения для объединенных ячеек отображаются как одно значение
    # При чтении через roo объединение зачастую уже учтено. 
    # В случае если есть явные объединения, их можно обработать отдельно. 

    cell
  rescue
    nil
  end
end
