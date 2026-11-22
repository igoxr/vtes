class CollectionImportsController < ApplicationController
  PER_PAGE = 100
  STATUSES = %w[all valid rejected].freeze

  def new
  end

  def create
    upload = params[:file]
    upload = nil unless upload.respond_to?(:read)
    result = Collection::CsvImport.call(upload)

    if result.success?
      CollectionImport.stage!(Current.user, result, filename: upload.original_filename)
      redirect_to collection_import_path
    else
      @errors = result.errors.map { |problem| problem_message(problem) }
      render :new, status: :unprocessable_content
    end
  end

  def show
    @import = Current.user.collection_import
    return redirect_to collection_path, notice: t(".none") if @import.nil?

    @status = STATUSES.include?(params[:status]) ? params[:status] : "all"
    scope = { "all" => @import.rows, "valid" => @import.valid_rows, "rejected" => @import.rejected_rows }.fetch(@status)
    page = [ Integer(params[:page].to_s, 10, exception: false).to_i, 1 ].max
    @valid_count = @import.valid_rows.count
    @rejected_count = @import.rejected_rows.count
    @current_count = Current.user.collection_items.count
    @page = Catalog::ResultPage.new(records: scope.offset((page - 1) * PER_PAGE).limit(PER_PAGE).to_a,
                                    page:, per_page: PER_PAGE, total_count: scope.count)
  end

  private
    # File-level problems reuse the catalog vocabulary (same CSV table parser);
    # the ones specific to the collection upload live under collection_imports.problems.
    def problem_message(problem)
      I18n.t("collection_imports.problems.#{problem.key}", default: :"catalog.import.problems.#{problem.key}",
                                                           **problem.to_h.except(:key))
    end
end
