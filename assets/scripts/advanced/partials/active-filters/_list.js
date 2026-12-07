import { getActiveFilters, toggleActiveFilters } from '../_active-filters.js';
import { updateActiveFiltersCount } from './header/_count.js';

const getActiveFiltersList = ({ activeFilters = getActiveFilters() } = {}) => {
  return activeFilters.querySelector('.advanced-search__active-filters--list');
};

const getActiveFiltersListItems = ({ activeFiltersList = getActiveFiltersList() } = {}) => {
  return activeFiltersList.querySelectorAll('.advanced-search__active-filters--list-item');
};

const getActiveFilterListItemButton = ({ activeFilterListItem } = {}) => {
  return activeFilterListItem.querySelector('button');
};

const createActiveFilter = ({
  activeFiltersList = getActiveFiltersList(),
  activeFiltersListItems = getActiveFiltersListItems(),
  label,
  updateCount = updateActiveFiltersCount
}) => {
  // Create a list item element
  const listItem = document.createElement('li');
  // Add the active filters list item class
  listItem.classList.add('advanced-search__active-filters--list-item');
  // Create a button element
  const button = document.createElement('button');
  // Set the button type to button
  button.type = 'button';
  // Add the active filter button class
  button.classList.add('filters__active--button');
  // Create a span element
  const span = document.createElement('span');
  // Add the active filter link text class
  span.classList.add('filters__active--link-text');
  // Set the span text content to the label
  span.textContent = label;
  // Append the span to the button
  button.appendChild(span);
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

const handleRemoveActiveFilter = ({
  activeFilterListItem,
  button,
  removeActiveFilterListItemElement = removeActiveFilterListItem,
  updateCount = updateActiveFiltersCount,
  toggleActiveFiltersSection = toggleActiveFilters
} = {}) => {
  // Add a click event listener to the button
  button.addEventListener('click', () => {
    // Remove the active filter list item from the DOM
    removeActiveFilterListItemElement({ activeFilterListItem });
    // Update the active filters count
    updateCount({ count: getActiveFiltersListItems().length });
    // Toggle the filters section
    toggleActiveFiltersSection({ hide: getActiveFiltersListItems().length === 0 });
  });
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
  getActiveFilterListItemButton,
  getActiveFiltersList,
  getActiveFiltersListItems,
  handleRemoveActiveFilter,
  initializeActiveFiltersList,
  removeActiveFilter,
  removeActiveFilterListItem
};
