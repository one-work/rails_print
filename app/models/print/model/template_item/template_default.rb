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
        cn_date: 'cn_date',
        time: 'time',
        cn_time: 'cn_time',
        datetime: 'datetime'
      }
    end

    def value_pr(pr)
      method = pr.method(kind)
      _value = [name.presence, value].compact.join('：')

      if [0, -1].include? method.arity
        method.call
      elsif method.arity == 1
        method.call(_value)
      else
        method.call(_value, **options)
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
      when 'date', 'time', 'cn_date', 'cn_time'
        now.to_fs(expr.to_sym)
      else
        code
      end
    end

  end
end
