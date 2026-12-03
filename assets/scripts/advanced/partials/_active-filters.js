import { initializeActiveFiltersHeader } from './active-filters/_header.js';
import { initializeActiveFiltersList } from './active-filters/_list.js';

const getActiveFilters = () => {
  return document.querySelector('.advanced-search__active-filters');
};

const toggleActiveFilters = ({ activeFilters = getActiveFilters(), hide = true } = {}) => {
  if (hide) {
    // Hide the active filters section
    activeFilters.style.display = 'none';
  } else {
    // Remove the `style` attribute from the active filters section to make it visible
    activeFilters.removeAttribute('style');
  }
};

const initializeActiveFilters = ({ initializeHeader = initializeActiveFiltersHeader, initializeList = initializeActiveFiltersList } = {}) => {
  // Initialize the active filters header
  initializeHeader();
  // Initialize the active filters list
  initializeList();
};

export {
  getActiveFilters,
  initializeActiveFilters,
  toggleActiveFilters
};
