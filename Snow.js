.pragma library

function settings(text) {
  if (text.length > 4096)
    return null

  try {
    const value = JSON.parse(text)
    if (!value || typeof value !== "object" || Array.isArray(value))
      return null

    const probability = value.probability === undefined ? 50 : value.probability
    if (!Number.isFinite(probability) || probability < 0 || probability > 100)
      return null

    const snowAnyway = value.snowAnyway === undefined ? false : value.snowAnyway
    if (typeof snowAnyway !== "boolean")
      return null

    return {
      latitude: coordinate(value.latitude, 90),
      longitude: coordinate(value.longitude, 180),
      probability: probability,
      snowAnyway: snowAnyway
    }
  } catch (error) {
    return null
  }
}

function coordinate(value, max) {
  return Number.isFinite(value) && Math.abs(value) <= max ? value : null
}

function weatherUrl(settings) {
  if (!settings || settings.snowAnyway || settings.probability === 0
      || settings.latitude === null || settings.longitude === null)
    return ""

  return "https://api.open-meteo.com/v1/forecast?latitude=" + settings.latitude.toFixed(2)
    + "&longitude=" + settings.longitude.toFixed(2)
    + "&current=temperature_2m&temperature_unit=celsius"
}

function temperature(output) {
  if (output.length > 8196 || !output.endsWith("\n200"))
    return NaN

  try {
    const weather = JSON.parse(output.slice(0, -4))
    const degrees = weather.current.temperature_2m
    return weather.current_units.temperature_2m === "°C" && Number.isFinite(degrees)
      ? degrees : NaN
  } catch (error) {
    return NaN
  }
}

function isCold(degrees) {
  return Number.isFinite(degrees) && degrees < 5
}

function localDelay(random) {
  return (30 + Math.floor(random() * 61)) * 60 * 1000
}

function snowfall(probability, random) {
  if (random() * 100 >= probability)
    return null

  return {
    durationSeconds: (2 + Math.floor(random() * 9)) * 60,
    density: 1 + Math.floor(random() * 3)
  }
}

function wantsSettings(payload) {
  if (typeof payload !== "string" || payload.length > 128)
    return false

  try {
    return JSON.parse(payload)?.settings === true
  } catch (error) {
    return false
  }
}

function overlayOptions(payload) {
  const preview = { durationSeconds: 30, density: 2 }
  if (typeof payload !== "string" || payload.length > 128)
    return preview

  try {
    const value = JSON.parse(payload)
    if (value
        && Number.isInteger(value.durationSeconds)
        && value.durationSeconds >= 30 && value.durationSeconds <= 600
        && Number.isInteger(value.density) && value.density >= 1 && value.density <= 3)
      return value
  } catch (error) {
    return preview
  }
  return preview
}
