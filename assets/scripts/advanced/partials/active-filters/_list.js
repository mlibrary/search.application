import { createActiveFilterButton, getActiveFilterListItemButton, handleRemoveActiveFilter } from './list/_button.js';
import { getActiveFilters, toggleActiveFilters } from '../_active-filters.js';
import { updateActiveFiltersCount } from './header/_count.js';

const getActiveFiltersList = ({ activeFilters = getActiveFilters() } = {}) => {
  return activeFilters.querySelector('.advanced-search__active-filters--list');
};

const getActiveFiltersListItems = ({ activeFiltersList = getActiveFiltersList() } = {}) => {
  return activeFiltersList.querySelectorAll('.advanced-search__active-filters--list-item');
};

const createActiveFilter = ({
  activeFiltersList = getActiveFiltersList(),
  activeFiltersListItems = getActiveFiltersListItems(),
  createActiveFilterButtonElement = createActiveFilterButton,
  label,
  updateCount = updateActiveFiltersCount
}) => {
  // Create a list item element
  const listItem = document.createElement('li');
  // Add the active filters list item class
  listItem.classList.add('advanced-search__active-filters--list-item');
  // Create the active filter button
  const button = createActiveFilterButtonElement({ label });
  // Append the button to the list item
  listItem.appendChild(button);
  // Append the list item to the active filters list
  activeFiltersList.appendChild(listItem);
  // Update the active filters count
  updateCount({ count: activeFiltersListItems.length + 1 });
};

const removeActiveFilterListItem = ({ activeFilterListItem }) => {
  activeFilterListItem.remove();
};

const removeActiveFilter = ({
  activeFilterListItemButton = getActiveFilterListItemButton,
  activeFilterListItems = getActiveFiltersListItems(),
  handleRemoveActiveFilterButton = handleRemoveActiveFilter
} = {}) => {
  // Loop through all active filter list items
  activeFilterListItems.forEach((activeFilterListItem) => {
    // Get the active filter list item button
    const button = activeFilterListItemButton({ activeFilterListItem });
    // Initialize the remove active filter button
    handleRemoveActiveFilterButton({ activeFilterListItem, button });
  });
};

const initializeActiveFiltersList = ({
  activeFiltersListItems = getActiveFiltersListItems(),
  initializeRemoveActiveFilter = removeActiveFilter,
  toggleActiveFiltersSection = toggleActiveFilters
} = {}) => {
  // Toggle the filters section
  toggleActiveFiltersSection({ hide: activeFiltersListItems.length === 0 });
  // Initialize the remove active filter buttons
  initializeRemoveActiveFilter();
};

export {
  createActiveFilter,
  getActiveFiltersList,
  getActiveFiltersListItems,
  initializeActiveFiltersList,
  removeActiveFilter,
  removeActiveFilterListItem
};
