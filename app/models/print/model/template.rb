module Print
  module Model::Template
    extend ActiveSupport::Concern

    included do
      attribute :name, :string
      attribute :spec, :string

      belongs_to :organ, class_name: 'Org::Organ', optional: true

      has_many :template_items

      has_one ->{ order(id: :desc) }, :template_task
      has_many :template_tasks
    end

    def code_kinds
      template_items.order(position: :asc).pluck(:code, :kind).to_h
    end

    def code_names
      template_items.load.pluck(:code, :name).to_h
    end

    def display_name
      name.presence || '未命名'
    end

  end
end
