// nearby.js
// "Lost & Found Around You" section.
// Part 1: search for a city with the free public Open-Meteo Geocoding API.
//         This API only gives city names and coordinates, nothing about F!en posts.
// Part 2: ask the F!en backend for the real statistics of the chosen city.
// The two APIs are kept separate on purpose.

// 1) Public API (cities and coordinates)
const GEOCODING_URL = "https://geocoding-api.open-meteo.com/v1/search";

// 2) F!en backend (real Lost and Found numbers)
// Change this address when the backend is published online.
const FIEN_API_URL = "http://localhost:8080";

// The city the user chose from the suggestions (null = nothing chosen yet)
let selectedCity = null;

// Elements of the section
const cityForm = document.querySelector("#city-form");
const cityInput = document.querySelector("#city-input");
const cityError = document.querySelector("#city-error");
const citySuggestions = document.querySelector("#city-suggestions");
const nearbyStatus = document.querySelector("#nearby-status");
const nearbyResult = document.querySelector("#nearby-result");
const nearbyCityName = document.querySelector("#nearby-city-name");
const recentList = document.querySelector("#recent-list");

// The last statistics we received (kept so we can redraw them if the language changes)
let lastStatistics = null;

// ---------- Small helpers ----------

// Shows a message under the form. type is "loading", "error", "empty" or "info".
function showStatus(type, message) {
  nearbyStatus.textContent = message;
  nearbyStatus.className = "status-message show " + type;
}

function clearStatus() {
  nearbyStatus.textContent = "";
  nearbyStatus.className = "status-message";
}

// Removes all suggestion buttons from the list.
function clearSuggestions() {
  citySuggestions.textContent = "";
}

// Hides the statistics box.
function hideResult() {
  nearbyResult.hidden = true;
  lastStatistics = null;
}

// ---------- Searching for cities (public API) ----------

// Sends a GET request like:
// https://geocoding-api.open-meteo.com/v1/search?name=Damanhur&count=10&language=ar&format=json
// and returns the list of cities (an empty list if nothing was found).
async function searchCities(cityName) {
  // URLSearchParams builds the query string and encodes special characters for us
  const parameters = new URLSearchParams({
    name: cityName,
    count: 10,
    language: "ar", // always Arabic: the F!en database stores Arabic names
    format: "json",
  });

  const response = await fetch(GEOCODING_URL + "?" + parameters.toString());

  if (!response.ok) {
    throw new Error("Geocoding request failed with status " + response.status);
  }

  const data = await response.json();

  // When there is no match, the API does not send a "results" field at all
  return data.results || [];
}

// ---------- Showing the suggestions ----------

// Creates one button for every city found.
function showSuggestions(cities) {
  clearSuggestions();

  for (const city of cities) {
    const item = document.createElement("li");
    const button = document.createElement("button");
    button.type = "button";
    button.className = "suggestion-button";

    // First line: city name
    button.textContent = city.name;

    // Second line: province / state and country (some cities have no admin1)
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

    // When the user clicks a suggestion, that city becomes the selected city
    button.addEventListener("click", function () {
      selectCity(city);
    });

    item.appendChild(button);
    citySuggestions.appendChild(item);
  }
}

// Saves the chosen city. Only the fields we need are kept.
function selectCity(city) {
  selectedCity = {
    name: city.name,
    admin1: city.admin1 || "",
    country: city.country || "",
    countryCode: city.country_code || "",
    latitude: city.latitude,
    longitude: city.longitude,
  };

  cityInput.value = selectedCity.name;
  clearSuggestions();

  // Our database only has Egyptian locations
  if (selectedCity.countryCode !== "EG") {
    showStatus("empty", getText("nearby.notEgypt"));
    return;
  }

  // Ask the F!en backend for the statistics of this city
  loadStatistics(selectedCity);
}

// ---------- Statistics from the F!en backend ----------

// Sends a GET request like:
// http://localhost:8080/api/public/stats/nearby?city=دمنهور&governorate=محافظة البحيرة
async function loadStatistics(city) {
  hideResult();

  // Without a governorate we cannot match the city with our locations
  if (city.admin1 === "") {
    showStatus("empty", getText("nearby.noMatch"));
    return;
  }

  showStatus("loading", getText("nearby.loadingStats"));

  try {
    const parameters = new URLSearchParams({
      city: city.name,
      governorate: city.admin1,
    });

    const response = await fetch(
      FIEN_API_URL + "/api/public/stats/nearby?" + parameters.toString(),
    );

    if (!response.ok) {
      throw new Error(
        "Statistics request failed with status " + response.status,
      );
    }

    const statistics = await response.json();

    // The user chose another city while we were waiting: ignore this old answer
    if (selectedCity !== city) {
      return;
    }

    if (statistics.matched === false) {
      showStatus("empty", getText("nearby.noMatch"));
      return;
    }

    if (statistics.total === 0) {
      showStatus("empty", getText("nearby.empty")); // empty state
      return;
    }

    clearStatus();
    showStatistics(statistics);
  } catch (error) {
    console.error(error);
    showStatus("error", getText("nearby.statsError")); // error state
  }
}

// Fills the table and the recent list, then shows the box.
function showStatistics(statistics) {
  lastStatistics = statistics;

  nearbyCityName.textContent = statistics.city + "، " + statistics.governorate;
  document.querySelector("#stat-total").textContent = statistics.total;
  document.querySelector("#stat-lost").textContent = statistics.lost;
  document.querySelector("#stat-found").textContent = statistics.found;

  // Build the recent reports list
  recentList.textContent = "";

  for (const report of statistics.recent) {
    const item = document.createElement("li");

    // A small coloured label: Lost or Found
    const tag = document.createElement("span");
    tag.className = "tag";
    if (report.type === "LOST") {
      tag.classList.add("tag-lost");
      tag.textContent = getText("nearby.lost");
    } else {
      tag.classList.add("tag-found");
      tag.textContent = getText("nearby.found");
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

// When the language changes, draw the labels again in the new language
document.addEventListener("languagechange", function () {
  if (lastStatistics !== null) {
    showStatistics(lastStatistics);
  }
});

// ---------- The search form ----------

// Checks the typed value. Returns an error message, or "" if it is fine.
function checkCityName(value) {
  if (value === "") {
    return getText("nearby.errRequired");
  }
  if (value.length < 2) {
    return getText("nearby.errShort");
  }
  return "";
}

cityForm.addEventListener("submit", async function (event) {
  event.preventDefault(); // stay on the page

  const cityName = cityInput.value.trim();

  // 1) Validate the input
  const errorMessage = checkCityName(cityName);
  cityError.textContent = errorMessage;
  cityInput.classList.toggle("invalid", errorMessage !== "");
  if (errorMessage !== "") {
    return;
  }

  // 2) Reset the previous search
  selectedCity = null;
  clearSuggestions();
  hideResult();
  showStatus("loading", getText("nearby.loadingCities"));

  // 3) Ask the public API
  try {
    const cities = await searchCities(cityName);

    if (cities.length === 0) {
      showStatus("empty", getText("nearby.noCities")); // empty state
      return;
    }

    showSuggestions(cities);
    showStatus("info", getText("nearby.chooseCity"));
  } catch (error) {
    // No network, blocked request, or the API answered with an error
    console.error(error);
    showStatus("error", getText("nearby.cityError")); // error state
  }
});
