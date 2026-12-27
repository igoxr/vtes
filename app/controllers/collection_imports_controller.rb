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

    respond_to do |format|
      format.html { load_rows }
      format.csv do
        if @import.applied?
          send_data @import.rejected_csv, type: "text/csv; charset=utf-8", filename: "collection-rejected-#{Date.current.iso8601}.csv"
        else
          redirect_to collection_import_path
        end
      end
    end
  end

  # Another tab may cancel the import between the lookup and the locked
  # re-read in apply!; that is the same outcome as confirming with no import.
  def confirm
    import = Current.user.collection_import
    return redirect_to collection_path, notice: t(".none") unless import&.pending?

    case import.apply!
    when :applied then redirect_to collection_import_path, notice: t(".applied")
    when :already_applied then redirect_to collection_import_path, notice: t(".already_applied")
    when :stale then redirect_to new_collection_import_path, alert: t(".stale")
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to collection_path, notice: t(".none")
  end

  def destroy
    import = Current.user.collection_import
    return redirect_to collection_path, notice: t(".none") unless import&.pending?

    import.destroy!
    redirect_to collection_path, notice: t(".destroyed")
  end

  private
    def load_rows
      @status = @import.applied? ? "rejected" : (STATUSES.include?(params[:status]) ? params[:status] : "all")
      scope = { "all" => @import.rows, "valid" => @import.valid_rows, "rejected" => @import.rejected_rows }.fetch(@status)
      page = [ Integer(params[:page].to_s, 10, exception: false).to_i, 1 ].max
      @valid_count = @import.valid_rows.count
      @rejected_count = @import.rejected_rows.count
      @current_count = Current.user.collection_items.count
      @page = Catalog::ResultPage.new(records: scope.includes(:printing).offset((page - 1) * PER_PAGE).limit(PER_PAGE).to_a,
                                      page:, per_page: PER_PAGE, total_count: scope.count)
    end

    # File-level problems reuse the catalog vocabulary (same CSV table parser);
    # the ones specific to the collection upload live under collection_imports.problems.
    def problem_message(problem)
      I18n.t("collection_imports.problems.#{problem.key}", default: :"catalog.import.problems.#{problem.key}",
                                                           **problem.to_h.except(:key))
    end
end
