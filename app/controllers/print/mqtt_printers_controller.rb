module Print
  class MqttPrintersController < BaseController
    before_action :set_mqtt_printer, only: [:show]

    def show
    end

    private
    def set_mqtt_printer
      @mqtt_printer = MqttPrinter.find params[:id]
    end

  end
end
