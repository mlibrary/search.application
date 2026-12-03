import { getActiveFilters, toggleActiveFilters } from '../_active-filters.js';
import { getActiveFiltersListItems } from './_list.js';

const getActiveFiltersHeader = ({ activeFilters = getActiveFilters() } = {}) => {
  return activeFilters.querySelector('.advanced-search__active-filters--header');
};

const getActiveFiltersCount = ({ activeFiltersHeader = getActiveFiltersHeader() } = {}) => {
  return activeFiltersHeader.querySelector('.advanced-search__active-filters--header-count');
};

const updateActiveFiltersCount = ({ activeFiltersCount = getActiveFiltersCount(), count = getActiveFiltersListItems().length } = {}) => {
  activeFiltersCount.textContent = `(${count})`;
};

const getActiveFiltersClearAllButton = ({ activeFiltersHeader = getActiveFiltersHeader() } = {}) => {
  return activeFiltersHeader.querySelector('.advanced-search__active-filters--header-clear');
};

const clearAllActiveFilters = ({ activeFiltersListItems = getActiveFiltersListItems() } = {}) => {
  // Loop through each active filter list item
  activeFiltersListItems.forEach((activeFiltersListItem) => {
    // Remove the active filter list item from the DOM
    activeFiltersListItem.remove();
  });
};

const handleClearAllActiveFilters = ({
  clearActiveFilters = clearAllActiveFilters,
  clearAllActiveFiltersButton = getActiveFiltersClearAllButton(),
  toggleActiveFiltersSection = toggleActiveFilters,
  updateCount = updateActiveFiltersCount
} = {}) => {
  clearAllActiveFiltersButton.addEventListener('click', () => {
    // Remove all active filters
    clearActiveFilters();
    // Update the active filters count
    updateCount({ count: 0 });
    // Toggle the filters section
    toggleActiveFiltersSection({ hide: true });
  });
};

const initializeActiveFiltersHeader = ({ initializeActiveFilterCount = updateActiveFiltersCount, initializeClearAllActiveFilters = handleClearAllActiveFilters } = {}) => {
  // Initialize the active filters count
  initializeActiveFilterCount();
  // Initialize the clear all active filters button
  initializeClearAllActiveFilters();
};

export {
  clearAllActiveFilters,
  getActiveFiltersClearAllButton,
  getActiveFiltersCount,
  getActiveFiltersHeader,
  handleClearAllActiveFilters,
  initializeActiveFiltersHeader,
  updateActiveFiltersCount
};
