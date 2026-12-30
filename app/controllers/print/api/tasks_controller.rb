module Print
  class Api::TasksController < Api::BaseController
    before_action :set_printer

    def create
      @task = @printer.raw_tasks.build(task_params)
      @task.raw = params[:raw]
      @task.save

      render json: { task_id: @task.id }
    end

    def template
      @task = @printer.template_tasks.build(task_params)
      @task.template_id = params[:template_id]
      @task.payload = params.fetch(:payload, {}).permit!
      @task.save

      render json: { task_id: @task.id }
    end

    def image
      @task = @printer.image_tasks.build(image_params)
      @task.set_esc do |pr|
        data, row, height = BmpUtil.to_bitmap_bytes(params[:file].path)
        pr.image(data, byteWidth: row, height: height)
      end
      @task.save

      render json: { task_id: @task.id }
    end

    private
    def set_printer
      @printer = MqttPrinter.find(params[:printer_id])
    end

    def image_params
      params.permit(:file)
    end

    def task_params
      params.permit(
        :raw,
        :uid,
        :template_id,
        :print_at,
        payload: {}
      )
    end

  end
end
