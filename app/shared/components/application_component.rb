module Components
  # Base of the app/shared ViewComponents: validates variant-like options (an unknown
  # name is an error, never a silent default) and merges the caller's class.
  class ApplicationComponent < ViewComponent::Base
    private
      def option!(value, allowed)
        value = value&.to_sym
        allowed.include?(value) ? value : raise(ArgumentError, "unknown option #{value.inspect}; expected one of #{allowed.compact.inspect}")
      end

      def class_names(*classes)
        classes.flatten.compact_blank.join(" ")
      end
  end
end
