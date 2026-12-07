import { getActiveFiltersHeader } from '../_header.js';
import { getActiveFiltersListItems } from '../_list.js';
import { toggleActiveFilters } from '../../_active-filters.js';
import { updateActiveFiltersCount } from './_count.js';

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

export {
  clearAllActiveFilters,
  getActiveFiltersClearAllButton,
  handleClearAllActiveFilters
};
