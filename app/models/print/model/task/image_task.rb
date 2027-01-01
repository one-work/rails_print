module Print
  module Model::Task::ImageTask
    extend ActiveSupport::Concern

    included do
      belongs_to :printer

      has_one_attached :file, service: :local

      after_create_commit :print, if: -> { printer.is_a? MqttPrinter }
    end

  end
end
