class LightningUiKit::TableComponent < LightningUiKit::BaseComponent
  renders_many :columns, ->(title, sort_key: nil, align: :left, cell: nil) do
    LightningUiKit::Table::ColumnComponent.new(title, sort_key: sort_key, align: align) { |row| capture_cell(row, &cell) }
  end
  renders_many :actions, ->(cell: nil) do
    LightningUiKit::Table::ActionComponent.new { |row| capture_cell(row, &cell) }
  end
  renders_one :bulk_actions

  # ViewComponent funnels slot blocks through Rails' `capture`, which discards
  # non-String return values (Integers, Dates, ...), rendering blank cells.
  # Route blocks around that wrapper via the cell: argument so capture_cell
  # can evaluate them instead.
  alias_method :__with_column_slot, :with_column
  def with_column(title, sort_key: nil, align: :left, &block)
    __with_column_slot(title, sort_key: sort_key, align: align, cell: block)
  end

  alias_method :__with_action_slot, :with_action
  def with_action(&block)
    __with_action_slot(cell: block)
  end

  def initialize(
    data:,
    selectable: false,
    select_name: "ids[]",
    row_id: :id,
    row_label: nil,
    row_url: nil,
    sort_key: nil,
    sort_direction: nil,
    sort_param: :sort,
    direction_param: :direction,
    selected_label: "selected",
    actions_title: "Actions",
    empty_message: "No data available"
  )
    @data = data
    @selectable = selectable
    @select_name = select_name
    @row_id = row_id
    @row_label = row_label
    @row_url = row_url
    @sort_key = sort_key
    @sort_direction = sort_direction
    @sort_param = sort_param
    @direction_param = direction_param
    @selected_label = selected_label
    @actions_title = actions_title
    @empty_message = empty_message
  end

  def selectable?
    @selectable
  end

  def interactive?
    selectable? || !@row_url.nil?
  end

  def row_value(row)
    row_attribute(row, @row_id)
  end

  # Accessible name for a row's selection checkbox: "Select <label>" when
  # row_label: is given (attribute/key or Proc), otherwise "Select row N".
  def row_checkbox_label(row, index)
    label = @row_label && row_attribute(row, @row_label)
    label.present? ? "Select #{label}" : "Select row #{index + 1}"
  end

  # The actions column sticks to the inline end so it stays reachable when
  # the table scrolls horizontally. Sticky cells need an opaque background;
  # hover/selected tints (translucent surface-hover) are layered on top as a
  # background-image so they match the rest of the row.
  def actions_header_classes
    "lui:sticky lui:end-0 lui:bg-surface lui:shadow-[inset_1px_0_0_var(--lui-theme-border-subtle)] lui:border-b lui:border-b-border lui:px-4 lui:py-2 lui:font-medium lui:whitespace-nowrap"
  end

  def actions_cell_classes(url)
    classes = "lui:sticky lui:end-0 lui:bg-surface lui:shadow-[inset_1px_0_0_var(--lui-theme-border-subtle)] lui:p-4 lui:border-b lui:border-border-subtle lui:group-last:border-b-0 lui:whitespace-nowrap lui:group-data-selected:bg-[linear-gradient(var(--lui-theme-surface-hover),var(--lui-theme-surface-hover))]"
    classes += " lui:group-hover:bg-[linear-gradient(var(--lui-theme-surface-hover),var(--lui-theme-surface-hover))]" if url || selectable?
    classes
  end

  def row_url_for(row)
    @row_url&.call(row)
  end

  def sorted_by?(column)
    column.sortable? && column.sort_key.to_s == current_sort_key
  end

  def sort_url(column)
    direction = (sorted_by?(column) && current_sort_direction == "asc") ? "desc" : "asc"
    query = current_query_parameters.merge(
      @sort_param.to_s => column.sort_key.to_s,
      @direction_param.to_s => direction
    )
    "#{current_path}?#{query.to_query}"
  end

  def sort_icon(column)
    return "chevron-up-down" unless sorted_by?(column)

    (current_sort_direction == "desc") ? "chevron-down" : "chevron-up"
  end

  def aria_sort(column)
    return unless sorted_by?(column)

    (current_sort_direction == "desc") ? "descending" : "ascending"
  end

  # Current sort state: the sort/direction request params when present
  # (validated), otherwise the explicit sort_key:/sort_direction: defaults.
  def current_sort_key
    sort_state[0]
  end

  def current_sort_direction
    sort_state[1]
  end

  def colspan
    columns.size + (selectable? ? 1 : 0) + (actions.present? ? 1 : 0)
  end

  def checkbox_input_classes
    <<~CLASSES.squish
      lui:peer lui:size-[1.125rem] lui:shrink-0 lui:cursor-pointer lui:appearance-none
      lui:rounded-[0.3125rem] lui:border lui:border-border-strong lui:bg-surface-input lui:shadow-sm
      lui:hover:border-border-hover lui:sm:size-4
      lui:checked:border-border-invert lui:checked:bg-surface-invert lui:checked:hover:border-border-invert
      lui:indeterminate:border-border-invert lui:indeterminate:bg-surface-invert lui:indeterminate:hover:border-border-invert
      lui:focus-visible:outline lui:focus-visible:outline-2 lui:focus-visible:outline-offset-2 lui:focus-visible:outline-focus
      lui:disabled:cursor-not-allowed lui:disabled:opacity-50
    CLASSES
  end

  def checkbox_icon_classes
    <<~CLASSES.squish
      lui:pointer-events-none lui:absolute lui:inset-0 lui:m-auto lui:size-4
      lui:stroke-foreground-invert lui:opacity-0
      lui:peer-checked:opacity-100 lui:peer-indeterminate:opacity-100 lui:sm:size-3.5
    CLASSES
  end

  private

  def row_attribute(row, key)
    case key
    when Proc
      key.call(row)
    else
      if row.is_a?(Hash)
        row[key] || row[key.to_s]
      elsif row.respond_to?(key)
        row.public_send(key)
      elsif row.respond_to?(:[])
        row[key] || row[key.to_s]
      end
    end
  end

  # Like Rails' `capture`, but preserves non-String block values so ERB can
  # `to_s` them: buffered markup wins, otherwise the raw value passes through.
  def capture_cell(row, &block)
    value = nil
    buffer = view_context.with_output_buffer { value = block.call(row) }
    buffer.presence || value
  end

  def sort_state
    @sort_state ||= begin
      url_key = current_query_parameters[@sort_param.to_s].to_s
      if url_key.empty?
        [@sort_key.to_s, normalize_direction(@sort_direction.to_s)]
      else
        [url_key, normalize_direction(current_query_parameters[@direction_param.to_s].to_s)]
      end
    end
  end

  def normalize_direction(direction)
    LightningUiKit::Sorting::DIRECTIONS.include?(direction) ? direction : "asc"
  end

  def current_query_parameters
    request&.query_parameters || {}
  end

  def current_path
    request&.path || ""
  end
end
