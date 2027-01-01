module Print
  class Admin::ImageTasksController < Admin::BaseController
    before_action :set_printer
    before_action :set_new_image_task, only: [:new, :create]

    private
    def set_printer
      @printer = Printer.find params[:printer_id]
    end

    def set_new_image_task
      @image_task = @printer.image_tasks.build(image_task_params)
    end

    def image_task_params
      params.fetch(:image_task, {}).permit(
        :file
      )
    end

  end
end
