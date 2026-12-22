module ModelsHelper
	# Maps the model method abbreviation to the full name.
	#
	# @param method [String] Abbreviation of the model method.
	# @return [String] Full name of the model method.
	def map_method_name(method)
		case method
		when 'mx'
		  return 'Maxent'
		when 'bc'
		  return 'Bioclim'
		when 'ch'
		  return 'Convex Hull'
		else
		  return method
		end
	end

	# Maps the model level number to the model level name.
	#
	# @param method [Number] Model's level.
	# @return [String] Name of the model's level.
	def map_level_name(level)
		case level
		when 1
		  return I18n.t('biomodelos.visor.models.level_1')
		when 2
		  return I18n.t('biomodelos.visor.models.level_2')
		else
		  return level
		end
	end

	# Maps the model status name.
	#
	# @param method [String] Model status.
	# @return [String] Model status in spanish.
	def map_status_name(status)
		case status
		when 'pendingValidation'
		  return I18n.t('biomodelos.visor.models.pending_validation')
		when 'Valid'
		  return I18n.t('biomodelos.visor.models.valid')
		when 'Developing'
		  return I18n.t('biomodelos.visor.models.developing')
		when 'Statistic'
			return I18n.t('biomodelos.visor.models.statistic')
		else
		  return status
		end
	end

	# Constructs a hash with options required to load a model from geoserver
	#
	# @param model [Model] Model object.
	# @return [Hash] Hash with options for the model to be loaded
	def gs_options(model)
		style = ""
		if model.threshold == "Continuous"
			style = "continuo"
		elsif model.level == 2
			style = "level2"
		else
			style = "binario"
		end
		return {
			"type" => "wmsLayer",
			"layer" => model.gsLayer,
			"styles" => style
		}
	end

	# Create json object with options to load a model layer
	#
	# @param model [Model] Model object.
	# @return [String] json object
  def model_layer(model)
    if model.gsLayer.nil? || model.threshold == "Continuous"
      return {
        "id" => model.modelID,
        "type" => "file",
        "fileName" => "/models/#{model.pngUrl}",
        "extentSize" => model.extentSize.nil? ? 'normal' : model.extentSize
      }.to_json
    else
      model_options = gs_options model
      model_options["wmsUrl"] = "/geoserver/wms"
      model_options["id"] = model.modelID
      return model_options.to_json
    end
  end

	# Create url to load model thumbnail
	#
	# @param model [Model] Model object.
	# @return [String] url to the thumbnail image
	def model_thumb(model)
		if model.gsLayer.nil?
		  return "/thumbs/#{model.thumbUrl}"
		else
			model_options = gs_options model
			url = "/geoserver/thumb"
			if model.threshold == "Continuous"
				url = "/geoserver/continuous_thumb"
			end
			return "#{url}?layer=#{model_options["layer"]}&styles=#{model_options["styles"]}"
		end
	end

	# Create model download url
	#
	# @param model [Model] Model object.
	# @return [String] url for download
	def model_zip(model)
		if model.gsLayer.nil?
			return {
				"type" => "file",
				"fileName" => "/zip/#{model.zipUrl}"
			}.to_json
		else
			model_options = gs_options model
			model_options["wmsUrl"] = "/geoserver/zip"
			return model_options.to_json
		end
	end

	# Gets the cover full name based on the db name.
	#
	# @param method [String] DB cover name (statCoverLC<n>, where <n> is eco_variables.layer_value)
	# @return [String] Full cover name if it exists.
	def get_cover_name(value)
		layer_value = value.to_s[/\AstatCoverLC(\d+)\z/, 1]
		return value if layer_value.nil?

		@covers_by_layer_value ||= EcoVariable.where.not(layer_value: nil).index_by(&:layer_value)
		eco_variable = @covers_by_layer_value[layer_value.to_i]
		eco_variable ? eco_variable.localized_name : value
	end
end
