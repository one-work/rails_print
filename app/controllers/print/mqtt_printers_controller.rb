module Print
  class MqttPrintersController < BaseController
    before_action :set_mqtt_printer, only: [:show, :test_print]

    def show
    end

    def test_print
      @mqtt_printer.test_print(type: params[:type])
    end

    private
    def set_mqtt_printer
      @mqtt_printer = MqttPrinter.find params[:id]
    end

  end
end
