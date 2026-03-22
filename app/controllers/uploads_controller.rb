class UploadsController < ApplicationController
  def new
    # форма для загрузки файла
  end

#   def create
#     uploaded_file = params[:file]
#     if uploaded_file
#       # логика обработки файла
#       # 1. сохранить файл (опционально)
#       # 2. запустить парсер
#       parser = DataParser.new(uploaded_file.tempfile.path)
#       parser.parse_and_store!
#       redirect_to analytics_path, notice: 'Файл успешно загружен и обработан.'
#     else
#       redirect_to new_upload_path, alert: 'Пожалуйста, выберите файл.'
#     end
#   end

  def create
    if params[:file].present?
      parser = DataParser.new(params[:file].path)
      parser.parse_and_store!
      redirect_to analytics_path, notice: 'Файл успешно обработан'
    else
      redirect_to new_upload_path, alert: 'Пожалуйста, выберите файл'
    end
  rescue => e
    redirect_to new_upload_path, alert: "Ошибка: #{e.message}"
  end
end
