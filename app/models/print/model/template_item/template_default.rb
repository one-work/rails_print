module Print
  module Model::TemplateItem::TemplateDefault
    extend ActiveSupport::Concern

    included do
      attribute :expr, :string

      enum :kind, {
        break_line: 'break_line',
        text: 'text',
        text_big: 'text_big',
        text_high: 'text_high',
        text_wide: 'text_wide',
        qrcode: 'qrcode',
        dash: 'dash'
      }

      enum :align, {
        left: 'left',
        center: 'center',
        right: 'right'
      }, default: 'left'

      enum :expr, {
        date: 'date',
        time: 'time',
        datetime: 'datetime'
      }
    end

    def value_pr(pr)
      case kind
      when 'time', 'date', 'datetime'
        pr.text "#{name}：#{value}"
      else
        method = pr.method(kind)
        if [0, -1].include? method.arity
          method.call
        elsif method.arity == 1
          method.call(name)
        else
          method.call(name, **options)
        end
      end
    end

    def options
      { align: align }
    end

    def value
      now = Time.current
      case expr
      when 'datetime'
        now.to_fs(:cn)
      when 'date'
        now.to_fs(:cn_date)
      when 'time'
        now.to_fs(:cn_time)
      else
        code
      end
    end

  end
end
