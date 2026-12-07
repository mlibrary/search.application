import { getActiveFilters } from '../_active-filters.js';
import { handleClearAllActiveFilters } from './header/_clear.js';
import { updateActiveFiltersCount } from './header/_count.js';

const getActiveFiltersHeader = ({ activeFilters = getActiveFilters() } = {}) => {
  return activeFilters.querySelector('.advanced-search__active-filters--header');
};

const initializeActiveFiltersHeader = ({ initializeActiveFilterCount = updateActiveFiltersCount, initializeClearAllActiveFilters = handleClearAllActiveFilters } = {}) => {
  // Initialize the active filters count
  initializeActiveFilterCount();
  // Initialize the clear all active filters button
  initializeClearAllActiveFilters();
};

export {
  getActiveFiltersHeader,
  initializeActiveFiltersHeader
};
