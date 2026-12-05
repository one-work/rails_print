module Print
  class MqttPrintersController < BaseController

    def show
    end

    private
    def set_mqtt_printer
      @mqtt_printer = MqttPrinter.find params[:id]
    end

  end
end
