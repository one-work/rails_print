module Print
  class Panel::TemplateTasksController < Panel::BaseController
    before_action :set_template

    def index
      @template_tasks = @template.template_tasks.order(id: :desc).page(params[:page])
    end

    private
    def set_template
      @template = Template.find params[:template_id]
    end

  end
end
