module Print
  module Model::TemplateItem::TemplateLine
    extend ActiveSupport::Concern

    included do
      attribute :unit, :string

      enum :kind, {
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

      validates :code, uniqueness: { scope: :template_id }
    end

    def value_pr(pr, value)
      return if value.blank?
      if unit.present?
        _value = "#{name}：#{value}#{unit}"
      else
        _value = "#{name}：#{value}"
      end

      method = pr.method(kind)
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

  end
end
