module LocalizedAttributes
	extend ActiveSupport::Concern

	def localized(attribute)
		value = self["#{attribute}_#{I18n.locale}"] if I18n.locale.to_s != "es" && has_attribute?("#{attribute}_#{I18n.locale}")
		value.presence || self[attribute]
	end

	def localized_name
		localized(:name)
	end

	def localized_description
		localized(:description)
	end
end
