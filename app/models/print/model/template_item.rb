module Print
  module Model::TemplateItem
    extend ActiveSupport::Concern

    included do
      attribute :type, :string
      attribute :name, :string
      attribute :code, :string
      attribute :position, :integer
      attribute :align, :string

      belongs_to :template

      positioned on: :template_id
    end

  end
end
