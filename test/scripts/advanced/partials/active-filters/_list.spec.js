import {
  createActiveFilter,
  getActiveFiltersList,
  getActiveFiltersListItems,
  initializeActiveFiltersList,
  removeActiveFilter,
  removeActiveFilterListItem
} from '../../../../../assets/scripts/advanced/partials/active-filters/_list.js';
import { createActiveFilterButton } from '../../../../../assets/scripts/advanced/partials/active-filters/list/_button.js';
import { expect } from 'chai';
import { getActiveFilters } from '../../../../../assets/scripts/advanced/partials/_active-filters.js';
import sinon from 'sinon';

describe('active filters list', function () {
  beforeEach(function () {
    // Apply HTML to the body
    document.body.innerHTML = `
      <div class="advanced-search__active-filters">
        <ul class="advanced-search__active-filters--list">
          <li class="advanced-search__active-filters--list-item"></li>
          <li class="advanced-search__active-filters--list-item"></li>
          <li class="advanced-search__active-filters--list-item"></li>
        </ul>
      </div>
    `;
  });

  describe('getActiveFiltersList()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFilters: getActiveFilters()
      };
    });

    afterEach(function () {
      args = null;
    });

    it('should return the active filters list', function () {
      expect(getActiveFiltersList(args), 'should return the active filters list').to.deep.equal(args.activeFilters.querySelector('ul'));
    });
  });

  describe('getActiveFiltersListItems()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFiltersList: getActiveFiltersList()
      };
    });

    afterEach(function () {
      args = null;
    });

    it('should return the active filters list items', function () {
      expect(getActiveFiltersListItems(args), 'should return the active filters list items').to.deep.equal(args.activeFiltersList.querySelectorAll('li'));
    });
  });

  describe('createActiveFilter()', function () {
    let updateActiveFiltersCountSpy = null;
    let createActiveFilterButtonStub = null;
    let args = null;
    let originalCount = null;
    let newListItem = null;

    beforeEach(function () {
      updateActiveFiltersCountSpy = sinon.spy();
      createActiveFilterButtonStub = sinon.stub().callsFake(({ label }) => {
        return createActiveFilterButton({ label });
      });
      args = {
        activeFiltersList: getActiveFiltersList(),
        activeFiltersListItems: getActiveFiltersListItems(),
        createActiveFilterButtonElement: createActiveFilterButtonStub,
        label: 'Active Filter',
        updateCount: updateActiveFiltersCountSpy
      };
      originalCount = args.activeFiltersListItems.length;

      // Call the function
      createActiveFilter(args);

      // Get the new list item
      newListItem = () => {
        return args.activeFiltersList.lastElementChild;
      };
    });

    afterEach(function () {
      updateActiveFiltersCountSpy = null;
      createActiveFilterButtonStub = null;
      originalCount = null;
      newListItem = null;
      args = null;
    });

    it('should create a list item', function () {
      expect(newListItem().tagName, 'should create a list item').to.equal('LI');
    });

    it('should add the active filters list item class', function () {
      expect(newListItem().classList.contains('advanced-search__active-filters--list-item'), 'should add the active filters list item class').to.be.true;
    });

    it('should call `createActiveFilterButton` with the correct arguments', function () {
      expect(createActiveFilterButtonStub.calledOnceWith({ label: args.label }), 'should call `createActiveFilterButton` with the correct arguments').to.be.true;
    });

    it('should create a button element inside the list item', function () {
      expect(newListItem().querySelector('button'), 'should create a button element inside the list item').to.exist;
    });

    it('should call `updateActiveFiltersCount` with the correct arguments', function () {
      expect(updateActiveFiltersCountSpy.calledOnceWith({ count: originalCount + 1 }), 'should call `updateActiveFiltersCount` with the correct arguments').to.be.true;
    });
  });

  describe('removeActiveFilterListItem()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFilterListItem: getActiveFiltersListItems()[0]
      };

      // Check that the list item still exists in the DOM
      expect(args.activeFilterListItem.isConnected, 'should still exist in the DOM before removal').to.be.true;

      // Call the function
      removeActiveFilterListItem(args);
    });

    afterEach(function () {
      args = null;
    });

    it('should remove the active filter list item from the DOM', function () {
      expect(args.activeFilterListItem.isConnected, 'should remove the active filter list item from the DOM').to.be.false;
    });
  });

  describe('removeActiveFilter()', function () {
    let getActiveFilterListItemButtonStub = null;
    let handleRemoveActiveFilterSpy = null;
    let args = null;

    beforeEach(function () {
      getActiveFilterListItemButtonStub = sinon.stub();
      handleRemoveActiveFilterSpy = sinon.spy();
      args = {
        activeFilterListItemButton: getActiveFilterListItemButtonStub,
        activeFilterListItems: getActiveFiltersListItems(),
        handleRemoveActiveFilterButton: handleRemoveActiveFilterSpy
      };

      // Call the function
      removeActiveFilter(args);
    });

    afterEach(function () {
      args = null;
      getActiveFilterListItemButtonStub = null;
      handleRemoveActiveFilterSpy = null;
    });

    it('should call `getActiveFilterListItemButton` with the correct arguments for every active filter list item', function () {
      args.activeFilterListItems.forEach((activeFilterListItem) => {
        expect(getActiveFilterListItemButtonStub.calledWithExactly({ activeFilterListItem }), 'should call `getActiveFilterListItemButton` with the correct arguments for every active filter list item').to.be.true;
      });
    });

    it('should call `handleRemoveActiveFilterButton` with the correct arguments for every active filter list item', function () {
      args.activeFilterListItems.forEach((activeFilterListItem) => {
        expect(handleRemoveActiveFilterSpy.calledWithExactly({ activeFilterListItem, button: getActiveFilterListItemButtonStub({ activeFilterListItem }) }), 'should call `handleRemoveActiveFilterButton` with the correct arguments for every active filter list item').to.be.true;
      });
    });
  });

  describe('initializeActiveFiltersList()', function () {
    let removeActiveFilterSpy = null;
    let toggleActiveFiltersSpy = null;
    let args = null;

    beforeEach(function () {
      removeActiveFilterSpy = sinon.spy();
      toggleActiveFiltersSpy = sinon.spy();
      args = {
        activeFiltersListItems: getActiveFiltersListItems(),
        initializeRemoveActiveFilter: removeActiveFilterSpy,
        toggleActiveFiltersSection: toggleActiveFiltersSpy
      };

      // Call the function
      initializeActiveFiltersList(args);
    });

    afterEach(function () {
      args = null;
      removeActiveFilterSpy = null;
      toggleActiveFiltersSpy = null;
    });

    it('should call `toggleActiveFiltersSection` with the correct arguments', function () {
      expect(toggleActiveFiltersSpy.calledOnceWithExactly({ hide: args.activeFiltersListItems.length === 0 }), 'should call `toggleActiveFiltersSection` with the correct arguments').to.be.true;
    });

    it('should call `initializeRemoveActiveFilter` with the correct arguments', function () {
      expect(removeActiveFilterSpy.calledOnceWithExactly(), 'should call `initializeRemoveActiveFilter` with the correct arguments').to.be.true;
    });
  });
});
