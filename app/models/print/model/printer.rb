module Print
  module Model::Printer
    extend ActiveSupport::Concern
    PREFIX = [0x1e, 0x10]
    TAG = [0x1b, 0x63]
    VOICE = [0x1b, 0x23, 0x23, 0x50, 0x4c, 0x4d, 0x43]
    TYPE = [0x1f, 0x2d, 0x4d, 0x01]

    included do
      attribute :type, :string
      attribute :name, :string
      attribute :encoding, :string, default: 'gb18030'
      attribute :dev_imei, :string, index: true
      attribute :dev_vendor, :string
      attribute :dev_tel, :string
      attribute :dev_spec, :string
      attribute :dev_cut, :boolean
      attribute :dev_step, :boolean
      attribute :dev_desc, :string
      attribute :dev_version, :string
      attribute :dev_type, :integer
      attribute :dev_cut_type, :integer
      attribute :extra, :json, default: {}

      enum :dev_type, {
        cpcl: 1,
        esc: 2
      }, default: 'esc', prefix: true

      enum :dev_cut_type, {
        full: 0,
        partial: 1
      }, default: 'full', prefix: true

      enum :encoding, {
        gb18030: 'gb18030',
        'utf-8': 'utf-8'
      }, default: 'gb18030', prefix: true

      has_many :printer_aims, dependent: :delete_all
      has_many :organs, through: :printer_aims
      accepts_nested_attributes_for :printer_aims, allow_destroy: true

      has_many :printer_logs, dependent: :delete_all
      has_many :tasks, dependent: :delete_all
      has_many :template_tasks, dependent: :delete_all
      has_many :raw_tasks, dependent: :delete_all
      has_many :deferred_tasks, dependent: :delete_all
      has_many :inner_tasks, dependent: :delete_all
      has_many :command_tasks, dependent: :delete_all

      after_save_commit :check_undo_tasks, if: -> { online && (saved_changes.keys & ['online', 'ready_at']).present? }
      after_save_commit :sync_to_organs!, if: -> { saved_change_to_online? }
    end

    def display_name
      name.presence || dev_imei
    end

    def assign_info(payload)
      infos = payload.split('#')

      self.extra = {
        '终端类型' => infos[0],
        '注册期限' => infos[3],
        '方案提供商编号' => infos[4],
        '方案编号' => infos[6]
      }
      self.dev_vendor = infos[2]
      self.dev_network = infos[5]
      self.dev_version = infos[7] # 版本序号
      self.dev_desc = infos[8] # 版本描述
      self.dev_tel = infos[9] # 4g 卡号
      self.dev_spec = infos[10] # 打印宽度
      self.dev_cut = infos[11]
    end

    def print_cmd(payload, task_id)
      task_bytes = task_id.bytes
      task_size = task_bytes.size
      payload_bytes = payload
      payload_size = [payload_bytes.size].pack('N').bytes
      x = Crc16Util.check(payload_bytes.map(&:to_16_str))
      check = [x].pack('n').bytes

      all = [task_size] + task_bytes + payload_size + payload_bytes + TAG + check
      all_size = [all.size].pack('N').bytes

      r = (PREFIX + all_size + all)
      cmd(r)
    end

    def voice(type = 0xc1)
      payload = VOICE + [type]
      print_cmd(payload, '1001')
    end

    # 最小为 4 - 15
    def set_volume(value = 0x32)
      payload = [0x1f, 0x28, 0x57, 0x02, 0x00]
      payload.concat([0x56])
      payload << value
      print_cmd(payload, '1002')
    end

    def open_box
      print_cmd [0x1b,0x70, 0x00, 0x19, 0xfa], '1002'
    end

    def set_dev_type!(type = 'esc')
      test_print(type: 'text', text: "切换打印模式为：#{type}")

      dev_type = self.class.dev_types[type]
      set_command_task!(
        note: '',
        arr: TYPE + [dev_type],
        payload: { dev_type: type }
      )
    end

    def set_step!(dev_step = true)
      if dev_step
        set_command_task!(
          note: '设置步进',
          arr: [0x1f, 0x2d, 0x35, 0x04, 0x00, 0x05, 0xc8, 0x00],
          payload: { dev_step: true }
        )
      else
        set_command_task!(
          note: '取消步进',
          arr: [0x1f, 0x2d, 0x35, 0x04, 0x01, 0x05, 0xc8, 0x00],
          payload: { dev_step: false }
        )
      end
    end

    def download_os(url = 'http://images.one.work/printer/printer_os_260623.bin')
      arr = [0x1f, 0x28, 0x75]
      size = url.bytes.size + 2
      arr.push size % 256, (size / 256.0).floor
      arr.push 0x55, 0x48
      arr.concat url.bytes

      set_raw_task!(text: url, arr: arr)
    end

    def set_server!(url = 'cloud.xcprinter.com')
      arr = [0x1f, 0x28, 0x75]
      size = url.bytes.size + 3
      arr.push size % 256, (size / 256.0).floor
      arr.push 0x53, 0x53
      arr.concat url.bytes
      arr.push 0x00

      set_raw_task!(text: url, arr: arr, completed_at: Time.current)
    end

    def set_server_linli!
      set_server!('cloud.linlishenghuo.com')
    end

    def set_deferred_task(text)
      task = deferred_tasks.build(note: text)
      task.set_esc do |pr|
        pr.text_big text, align: 'center'
        pr.text Time.current.to_fs(:human), align: 'center'
        pr.break_line
        pr.dash
        pr.qrcode 'https://mp.weixin.qq.com/a/~~zXITJEQ23vc~jn5axJtbFCpPYLjxo7Ymug~~', align: 'center'
        pr.text 'WIFI 配网小程序', align: 'center'
        pr.dash
        pr.qrcode dev_imei, align: 'center'
        pr.text '扫码绑定', align: 'center'
      end
      task
    end

    def set_welcome_task(text)
      task = deferred_tasks.build(note: text)
      task.set_esc do |pr|
        pr.text_big text, align: 'center'
        pr.text Time.current.to_fs(:human), align: 'center'
        pr.break_line
        pr.dash
        pr.qrcode show_url, align: 'center'
        pr.text '扫码了解详情', align: 'center'
      end
      task
    end

    def set_deferred_task!(text)
      task = set_deferred_task(text)
      task.save
    end

    def set_deferred_test(text = '自测页')
      task = deferred_tasks.build(note: text)
      task.set_raw_array([0x12, 0x54])
    end

    def set_command_task!(note:, arr:, payload:)
      task = command_tasks.build(note: note, payload: payload)
      task.set_raw_array arr
      task.save!
      task
    end

    def set_raw_task(text:, arr:, completed_at: nil)
      raw_task = raw_tasks.build(note: text, completed_at: completed_at)
      raw_task.set_raw_array arr
      raw_task
    end

    def set_raw_task!(text:, arr:, completed_at: nil)
      task = set_raw_task(text: text, arr: arr, completed_at: completed_at)
      task.save
    end

    def check_undo_tasks
      tasks.todo.map do |task|
        r = task.print
        logger.debug r
      end
    end

    def test_print(type: nil, text: '文字打印')
      task = raw_tasks.build

      case type
      when 'text'
        task.note = '文字测试'
        task.set_esc! { |pr| pr.text text, align: 'center' }
      when 'qrcode'
        task.note = '二维码测试'
        task.set_esc! { |pr| pr.qrcode dev_imei, align: 'center' }
      when 'bar'
        task.note = '条码测试'
        task.set_esc! { |pr| pr.barcode dev_imei }
      when 'image'
        task.set_raw_array!(test_image_data)
      else
        task.set_raw_array!([0x12, 0x54])
      end
    end

    def dev_qrcode
      QrcodeUtil.data_url(dev_imei)
    end

    def webhook_url(action: 'create')
      Rails.app.routes.url_for(
        controller: 'print/api/tasks',
        action: action,
        printer_id: id
      )
    end

    def show_url
      Rails.app.routes.url_for(
        controller: 'print/mqtt_printers',
        action: 'show',
        id: id
      )
    end

    def sync_to_organs!
      organs.find_each do |organ|
        organ.set_printer_online!
      end
    end

  end
end
