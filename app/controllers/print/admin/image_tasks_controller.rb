module Print
  class Admin::ImageTasksController < Admin::BaseController
    before_action :set_printer
    before_action :set_new_image_task, only: [:new, :create]

    def create
      @image_task.set_esc do |pr|
        @image_task.file.open do |f|
          data, row, height = BmpUtil.to_bitmap_bytes(f.path)
          pr.image(data, byteWidth: row, height: height)
        end
      end
      @image_task.save
    end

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
