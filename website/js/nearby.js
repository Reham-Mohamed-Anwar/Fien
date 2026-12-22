// public API for cities
const GEOCODING_URL = "https://geocoding-api.open-meteo.com/v1/search";

// F!en backend (change this address when the backend is online)
const FIEN_API_URL = "http://localhost:8080";

// the city chosen from the suggestions (null = nothing chosen yet)
let selectedCity = null;

// page elements
const cityForm = document.querySelector("#city-form");
const cityInput = document.querySelector("#city-input");
const cityError = document.querySelector("#city-error");
const citySuggestions = document.querySelector("#city-suggestions");
const nearbyStatus = document.querySelector("#nearby-status");
const nearbyResult = document.querySelector("#nearby-result");
const nearbyCityName = document.querySelector("#nearby-city-name");
const recentList = document.querySelector("#recent-list");


// shows a message. type: "loading", "error", "empty" or "info".
function showStatus(type, message) {
  nearbyStatus.textContent = message;
  nearbyStatus.className = "status-message show " + type;
}
function clearStatus() {
  nearbyStatus.textContent = "";
  nearbyStatus.className = "status-message";
}
function clearSuggestions() {
  citySuggestions.textContent = "";
}
function hideResult() {
  nearbyResult.hidden = true;
}

//  searching cities (public API)
// returns the list of cities found (empty list if none).
async function searchCities(cityName) {
  const parameters = new URLSearchParams({
    name: cityName,
    count: 10,
    language: "ar", // the F!en database stores Arabic names
    format: "json"
  });

  const response = await fetch(GEOCODING_URL + "?" + parameters.toString());
  if (!response.ok) {
    throw new Error("Geocoding request failed with status " + response.status);
  }

  const data = await response.json();
  // no match: the API sends no results field
  return data.results || [];
}

//  suggestions
// creates one button for every city found.
function showSuggestions(cities) {
  clearSuggestions();
  for (const city of cities) {
    const item = document.createElement("li");
    const button = document.createElement("button");
    button.type = "button";
    button.className = "suggestion-button";

    // first line: city name
    button.textContent = city.name;
    // second line: governorate and country (admin1 may be missing)
    const details = document.createElement("small");
    const parts = [];
    if (city.admin1) {
      parts.push(city.admin1);
    }
    if (city.country) {
      parts.push(city.country);
    }
    details.textContent = parts.join(", ");
    button.appendChild(details);

    button.addEventListener("click", function () {
      selectCity(city);
    });

    item.appendChild(button);
    citySuggestions.appendChild(item);
  }
}

// saves the chosen city (only the fields we need).
function selectCity(city) {
  selectedCity = {
    name: city.name,
    admin1: city.admin1 || "",
    countryCode: city.country_code || ""
  };

  cityInput.value = selectedCity.name;
  clearSuggestions();

  // our database only has Egyptian locations
  if (selectedCity.countryCode !== "EG") {
    showStatus("empty", "This service currently covers cities in Egypt only.");
    return;
  }

  loadStatistics(selectedCity);
}

//  statistics (F!en backend)
// example request:
// http://localhost:8080/api/public/stats/nearby?city=دمنهور&governorate=محافظة البحيرة
async function loadStatistics(city) {
  hideResult();
  // no governorate: we cannot match the city
  if (city.admin1 === "") {
    showStatus("empty", "We could not match this city with F!en locations.");
    return;
  }

  showStatus("loading", "Loading reports...");

  try {
    const parameters = new URLSearchParams({
      city: city.name,
      governorate: city.admin1
    });

    const response = await fetch(FIEN_API_URL + "/api/public/stats/nearby?" + parameters.toString());

    if (!response.ok) {
      throw new Error("Statistics request failed with status " + response.status);
    }

    const statistics = await response.json();

    // the user chose another city meanwhile: ignore this old answer
    if (selectedCity !== city) {
      return;
    }

    if (statistics.matched === false) {
      showStatus("empty", "We could not match this city with F!en locations.");
      return;
    }

    if (statistics.total === 0) {
      showStatus("empty", "No reports have been published in this city yet.");
      return;
    }

    clearStatus();
    showStatistics(statistics);
  } catch (error) {
    console.error(error);
    showStatus("error", "Could not load reports from F!en right now. Please try again later.");
  }
}

// fills the table and the recent list, then shows the box.
function showStatistics(statistics) {
  nearbyCityName.textContent = statistics.city + "، " + statistics.governorate;
  document.querySelector("#stat-total").textContent = statistics.total;
  document.querySelector("#stat-lost").textContent = statistics.lost;
  document.querySelector("#stat-found").textContent = statistics.found;

  recentList.textContent = "";

  for (const report of statistics.recent) {
    const item = document.createElement("li");

    // label: Lost or Found
    const tag = document.createElement("span");
    tag.className = "tag";
    if (report.type === "LOST") {
      tag.classList.add("tag-lost");
      tag.textContent = "Lost";
    } else {
      tag.classList.add("tag-found");
      tag.textContent = "Found";
    }

    const category = document.createElement("span");
    category.textContent = report.categoryName;

    const date = document.createElement("span");
    date.textContent = report.postDate;

    item.appendChild(tag);
    item.appendChild(category);
    item.appendChild(date);
    recentList.appendChild(item);
  }

  nearbyResult.hidden = false;
}

//  search form
// returns an error message, or "" if the value is fine.
function checkCityName(value) {
  if (value === "") {
    return "Please type a city name.";
  }
  if (value.length < 2) {
    return "The city name must be at least 2 characters.";
  }
  return "";
}

cityForm.addEventListener("submit", async function (event) {
  event.preventDefault(); // stay on the page

  const cityName = cityInput.value.trim();

  // 1) validate
  const errorMessage = checkCityName(cityName);
  cityError.textContent = errorMessage;
  cityInput.classList.toggle("invalid", errorMessage !== "");
  if (errorMessage !== "") {
    return;
  }

  // 2) reset the previous search
  selectedCity = null;
  clearSuggestions();
  hideResult();
  showStatus("loading", "Searching for cities...");

  // 3) ask the public API
  try {
    const cities = await searchCities(cityName);

    if (cities.length === 0) {
      showStatus("empty", "No cities found. Try another spelling.");
      return;
    }

    showSuggestions(cities);
    showStatus("info", "Choose your city from the list.");
  } catch (error) {
    // no network, blocked request, or API error
    console.error(error);
    showStatus("error", "Could not search for cities. Check your connection and try again.");
  }
});
