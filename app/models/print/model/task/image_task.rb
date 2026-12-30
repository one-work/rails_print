module Print
  module Model::Task::ImageTask
    extend ActiveSupport::Concern

    included do
      belongs_to :printer

      has_one_attached :file, service: :local

      after_create_commit :print, if: -> { printer.is_a? MqttPrinter }
    end

    def print_img!
      set_esc! do |pr|
        file.open do |f|
          data, row, height = BmpUtil.to_bitmap_bytes(f.path)
          pr.image(data, byteWidth: row, height: height)
        end
      end
    end

  end
end
