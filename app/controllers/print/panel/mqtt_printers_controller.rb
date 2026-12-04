module Print
  class Panel::MqttPrintersController < Panel::BaseController
    before_action :set_mqtt_printer, only: [:show, :edit, :update, :destroy, :actions, :organ, :dev_type, :step, :ping]

    def index
      q_params = {}
      q_params.merge! params.permit(:dev_imei, :online, :id)

      @mqtt_printers = MqttPrinter.includes(printer_aims: :organ).where(q_params).order(ready_at: :desc).page(params[:page])
    end

    def search_organs
      @organs = Org::Organ.default_where('name-like': params['name-like'])
    end

    def dev_type
      @mqtt_printer.set_dev_type!(params[:dev_type])
      @mqtt_printer.dev_type = params[:dev_type] # 此处只是为了前端展示，所以不存储
    end

    def step
      @mqtt_printer.set_step!(params[:dev_step])
      @mqtt_printer.dev_step = params[:dev_step] # 此处只是为了前端展示，所以不存储
    end

    def ping
      @mqtt_printer.test_print
      head :ok
    end

    private
    def set_mqtt_printer
      @mqtt_printer = MqttPrinter.find(params[:id])
    end

    def filter_columns
      {
        'online' => { type: 'dropdown', default: true },
        'dev_imei' => { type: 'search', default: true },
        'id' => { type: 'search', default: true }
      }
    end

    def mqtt_printer_params
      params.fetch(:mqtt_printer, {}).permit(
        :online
      )
    end

  end
end
