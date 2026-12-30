module Print
  module Model::Task
    extend ActiveSupport::Concern

    included do
      attribute :type, :string
      attribute :aim, :string
      attribute :uid, :string
      attribute :print_at, :datetime
      attribute :completed_at, :datetime
      attribute :raw, :string, comment: '经过Base64压缩的字节码'
      attribute :note, :string

      scope :todo, -> { where(completed_at: nil) }

      after_save_commit :online_printer!, if: -> { saved_change_to_completed_at? }
    end

    def body(split = '')
      raw_arr.map(&:to_16_str).join(split)
    end

    def raw_arr
      Base64.decode64(raw.to_s).unpack('C*')
    end

    def set_raw_array(raw)
      self.raw = Base64.encode64(raw.pack('C*'))
    end

    def set_raw_array!(arr)
      set_raw_array(arr)
      save
    end

    def print_base
      encoding = printer&.encoding || 'gb18030'

      if printer&.dev_type_cpcl?
        if printer.dev_spec == '58'
          BaseCpcl.new(width: 48, height: 40, encoding: encoding)
        else
          BaseCpcl.new(encoding: encoding)
        end
      else
        BaseEsc.new(encoding: encoding)
      end
    end

    def set_esc
      pr = print_base
      yield pr
      bytes = pr.render

      if printer&.dev_cut_type_full?
        arr = bytes + [0x1b, 0x69]
      else
        arr = bytes + [0x1b, 0x6d]
      end
      logger.debug "\e[35m  DeviceUniId: #{arr}  \e[0m"

      self.set_raw_array(arr)
    end

    def set_esc!(&block)
      set_esc(&block)
      self.save
      self
    end

    def print
      printer.print_cmd(raw_arr, id) if printer
    end

    def online_printer!
      printer.update online: true unless printer.online
    end

  end
end
