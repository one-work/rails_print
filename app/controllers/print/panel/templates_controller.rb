module Print
  class Panel::TemplatesController < Panel::BaseController

    def index
      @templates = Template.includes(:template_task).order(id: :desc).page(params[:page])
    end

    private
    def template_params
      params.fetch(:template, {}).permit(
        :name,
        :global
      )
    end

  end
end
