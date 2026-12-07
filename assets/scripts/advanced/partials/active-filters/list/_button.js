import { getActiveFiltersListItems, removeActiveFilterListItem } from '../_list.js';
import { toggleActiveFilters } from '../../_active-filters.js';
import { updateActiveFiltersCount } from '../header/_count.js';

const getActiveFilterListItemButton = ({ activeFilterListItem } = {}) => {
  return activeFilterListItem.querySelector('button');
};

const handleRemoveActiveFilter = ({
  activeFilterListItem,
  button,
  removeActiveFilterListItemElement = removeActiveFilterListItem,
  updateCount = updateActiveFiltersCount,
  toggleActiveFiltersSection = toggleActiveFilters
} = {}) => {
  // If `activeFilterListItem` is not provided, get it from the button's parent element
  const listItem = activeFilterListItem || button.parentElement;
  // Add a click event listener to the button
  button.addEventListener('click', () => {
    // Remove the active filter list item from the DOM
    removeActiveFilterListItemElement({ activeFilterListItem: listItem });
    // Update the active filters count
    updateCount({ count: getActiveFiltersListItems().length });
    // Toggle the filters section
    toggleActiveFiltersSection({ hide: getActiveFiltersListItems().length === 0 });
  });
};

const createActiveFilterButton = ({
  handleRemoveActiveFilterButton = handleRemoveActiveFilter,
  label
} = {}) => {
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
  // Initialize the remove active filter button
  handleRemoveActiveFilterButton({ button });
  // Return the button element
  return button;
};

export {
  createActiveFilterButton,
  getActiveFilterListItemButton,
  handleRemoveActiveFilter
};
