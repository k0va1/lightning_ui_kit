class LightningUiKit::ToastComponent < LightningUiKit::BaseComponent
  def initialize(autodismiss: true, dismiss_after: 3000, **options)
    @autodismiss = autodismiss
    @dismiss_after = dismiss_after
    @options = options
  end

  # The full-width positioning strip ignores pointer events so it never blocks
  # clicks on the page behind it; only the toast itself is interactive.
  def classes
    merge_classes(["lui:pointer-events-none lui:w-full lui:flex lui:justify-center lui:fixed lui:bottom-5", @options[:class]].compact.join(" "))
  end

  def close_button_classes
    "lui:ms-auto lui:-mx-1.5 lui:-my-1.5 lui:shrink-0 lui:bg-surface-secondary lui:text-foreground-secondary lui:hover:text-foreground " \
      "lui:rounded-lg lui:p-1.5 lui:hover:bg-surface-tertiary lui:inline-flex lui:items-center lui:justify-center lui:h-8 lui:w-8 lui:cursor-pointer #{FOCUS_RING}"
  end
end
