/**
 * weather.js – Open-Meteo weather module for WeatherNow
 *
 * Usage:
 *   import { getWeather, describeWeather } from "./weather.js";
 *
 *   const { name, current } = await getWeather("Puducherry");
 *   console.log(`${name}: ${current.temperature_2m}°C – ${describeWeather(current.weather_code)}`);
 */

// ---------------------------------------------------------------------------
// getWeather(city) → { name, country, current, daily }
// ---------------------------------------------------------------------------
export async function getWeather(city) {
  // 1. City name -> coordinates
  const geoRes = await fetch(
    `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(city)}&count=1`
  );
  if (!geoRes.ok) throw new Error("Geocoding request failed");
  const geo = await geoRes.json();
  if (!geo.results?.length) throw new Error("City not found");
  const { latitude, longitude, name, country } = geo.results[0];

  // 2. Coordinates -> weather
  const params = new URLSearchParams({
    latitude,
    longitude,
    current:
      "temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m",
    daily:
      "temperature_2m_max,temperature_2m_min,precipitation_probability_max",
    timezone: "auto",
  });
  const res = await fetch(`https://api.open-meteo.com/v1/forecast?${params}`);
  if (!res.ok) throw new Error("Weather request failed");
  const data = await res.json();

  return { name, country, current: data.current, daily: data.daily };
}

// ---------------------------------------------------------------------------
// describeWeather(code) → human-readable WMO weather condition string
// ---------------------------------------------------------------------------
export function describeWeather(code) {
  if (code === 0) return "Clear sky";
  if (code <= 3) return "Partly cloudy / overcast";
  if (code <= 48) return "Fog";
  if (code <= 57) return "Drizzle";
  if (code <= 67) return "Rain";
  if (code <= 77) return "Snow";
  if (code <= 82) return "Rain showers";
  if (code <= 86) return "Snow showers";
  return "Thunderstorm";
}

// ---------------------------------------------------------------------------
// Render weather into DOM elements (IDs must exist in your HTML)
// ---------------------------------------------------------------------------
export function renderWeather({ name, current }) {
  document.querySelector("#city").textContent = name;
  document.querySelector("#temp").textContent = `${current.temperature_2m}°C`;
  document.querySelector(
    "#feels"
  ).textContent = `Feels like ${current.apparent_temperature}°C`;
  document.querySelector(
    "#humidity"
  ).textContent = `${current.relative_humidity_2m}%`;
  document.querySelector(
    "#wind"
  ).textContent = `${current.wind_speed_10m} km/h`;
  document.querySelector("#condition").textContent = describeWeather(
    current.weather_code
  );
}

// ---------------------------------------------------------------------------
// Quick smoke-test (run directly: node --input-type=module < weather.js)
// ---------------------------------------------------------------------------
// import { getWeather } from "./weather.js";
//
// getWeather("London")
//   .then((w) => console.log(`${w.name}: ${w.current.temperature_2m}°C`))
//   .catch((err) => console.error(err.message));
