class AnalyticsController < ApplicationController
  def index
    @weeks = WeekData.includes(:region).order(start_of_week: :desc)
  end

  def download
    # грузим последние данные за выбранную неделю или по умолчанию за текущую
    # — сюда добавьте логику выбора
    week_start = params[:week_start] ? Date.parse(params[:week_start]) : Date.today.beginning_of_week(:monday)
    week_end = week_start + 6.days

    records = WeekData.includes(:region).where(start_of_week: week_start)
    csv_data = generate_csv(records)

    send_data csv_data, filename: "week_#{week_start}_to_#{week_end}.csv"
  end

  private

  def generate_csv(records)
    CSV.generate(headers: true) do |csv|
      csv << ['Регион', 'Код региона', 'Неделя', 'Общие загруженные', 'Нет бюллетеней', 'Числовых значений']
      records.each do |wr|
        csv << [wr.region.name, wr.region.code, "#{wr.start_of_week} - #{wr.end_of_week}",
                wr.total_loaded_count, wr.total_ballot_not_count, wr.total_numeric_value_count]
      end
    end
  end
end