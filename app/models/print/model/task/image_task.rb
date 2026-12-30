module Print
  module Model::Task::ImageTask
    extend ActiveSupport::Concern

    included do
      belongs_to :printer

      has_one_attached :file, service: :local

      #after_save_commit :print_img!, if: -> { attachment_changes['file'].present? && file.attached? }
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
