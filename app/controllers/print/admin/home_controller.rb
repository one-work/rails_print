module Print
  class Admin::HomeController < Admin::BaseController
    before_action :set_printer, only: [:task]

    def index
      @mqtt_printers = MqttPrinter.includes(:printer_aims).where(printer_aims: { organ_id: current_organ.id }).page(params[:page])
      @bluetooth_printers = BluetoothPrinter.includes(:printer_aims).where(printer_aims: { organ_id: current_organ.id }).page(params[:page])
    end

    def bind
      @mqtt_printers = MqttPrinter.includes(:printer_aims).where(printer_aims: { organ_id: current_organ.id, aim: 'demo' }).page(params[:page])
    end

    def scan
      if params[:result].include?('&')
        name, addr = params[:result].split('&')

        printer = BluetoothPrinter.find_or_create_by(name: name, bluetooth_addr: addr)
        printer.save
      else
        result = Rails.app.routes.recognize_path(params[:result])
        printer = MqttPrinter.find result[:id]
      end

      printer.printer_aims.find_or_initialize_by(aim: 'demo', **default_form_params)
      printer.save!
    end

    def replace
      printer_aim = PrinterAim.where(aim: 'demo', **default_params).take
      mqtt_printer = MqttPrinter.find_by(dev_imei: params[:result])

      if printer_aim
        printer_aim.printer = mqtt_printer
        printer_aim.save!
      else
        mqtt_printer.printer_aims.build(aim: 'demo', **default_form_params)
        mqtt_printer.save!
      end
    end

    def replace_bluetooth
      printer_aim = PrinterAim.where(aim: 'demo', **default_params).take
      mqtt_printer = MqttPrinter.find_by(dev_imei: params[:result])

      if printer_aim
        printer_aim.printer = mqtt_printer
        printer_aim.save!
      else
        mqtt_printer.printer_aims.build(aim: 'demo', **default_form_params)
        mqtt_printer.save!
      end
    end

    def inner
      @printer_aims = PrinterAim.includes(:printer).where(printer: { online: true }, aim: params[:aim], **default_params)
      if @printer_aims.blank?
        @printer_aims = PrinterAim.includes(:printer).where(printer: { online: true }, **default_params)
      end

      if request.variant.include?(:native)
        @task = set_task
      elsif @printer_aims.length == 1
        @printer = @printer_aims.take.printer
        if params.exclude?(:dev_type) && @printer.dev_type == 'cpcl' || (params.include?(:dev_type) && @printer.dev_type != params[:dev_type])
          render :inner_type
        else
          @task = set_task_with_printer(@printer)
          if @printer.is_a? Print::BluetoothPrinter
            @data = {
              device: @printer.name,
              raw: @task.raw
            }
          else
            render 'alert_message', locals: { message: '打印指令已下发至云打印机，网络不好可能存在一定延迟！' }
          end
        end
      elsif @printer_aims.length > 1
        render :inner_choose
      else
        @task = set_task
        @data = {
          raw: @task.raw
        }
        render :inner_blank
      end
    end

    def task
      if params.exclude?(:dev_type) && @printer.dev_type == 'cpcl' || (params.include?(:dev_type) && @printer.dev_type != params[:dev_type])
        render :inner_type
      else
        @task = set_task_with_printer(@printer)

        if @printer.is_a? Print::BluetoothPrinter
          @data = {
            device: @printer.name,
            raw: @task.raw
          }
          render :inner
        else
          render 'alert_message', locals: { message: '打印指令已下发至云打印机，网络不好可能存在一定延迟！' }
        end
      end
    end

    private
    def set_printer
      @printer = Printer.find params[:printer_id]
    end

    def set_task
      if params[:task_id]
        task = Task.find params[:task_id]
      else
        task = InnerTask.new(gid: params[:gid], aim: params[:aim])
        task.generate_raw
      end
      task
    end

    def set_task_with_printer(printer)
      if params[:task_id]
        task = Task.find params[:task_id]
        task.printer = printer
        task.save
      else
        task = printer.inner_tasks.build(gid: params[:gid], aim: params[:aim])
        task.save
      end
      task
    end

  end
end
