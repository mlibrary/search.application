import { getActiveFiltersHeader } from '../_header.js';
import { getActiveFiltersListItems } from '../_list.js';

const getActiveFiltersCount = ({ activeFiltersHeader = getActiveFiltersHeader() } = {}) => {
  return activeFiltersHeader.querySelector('.advanced-search__active-filters--header-count');
};

const updateActiveFiltersCount = ({ activeFiltersCount = getActiveFiltersCount(), count = getActiveFiltersListItems().length } = {}) => {
  activeFiltersCount.textContent = `(${count})`;
};

export {
  getActiveFiltersCount,
  updateActiveFiltersCount
};
