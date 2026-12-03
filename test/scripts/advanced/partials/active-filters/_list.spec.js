import {
  createActiveFilter,
  getActiveFilterListItemButton,
  getActiveFiltersList,
  getActiveFiltersListItems,
  handleRemoveActiveFilter,
  initializeActiveFiltersList,
  removeActiveFilter,
  removeActiveFilterListItem
} from '../../../../../assets/scripts/advanced/partials/active-filters/_list.js';
import { expect } from 'chai';
import { getActiveFilters } from '../../../../../assets/scripts/advanced/partials/_active-filters.js';
import sinon from 'sinon';

describe('active filters list', function () {
  beforeEach(function () {
    // Apply HTML to the body
    document.body.innerHTML = `
      <div class="advanced-search__active-filters">
        <ul class="advanced-search__active-filters--list">
          <li class="advanced-search__active-filters--list-item">
            <button type="button" class="filters__active--button">
              <span class="filters__active--link-text">Active Filter</span>
            </button>
          </li>
          <li class="advanced-search__active-filters--list-item">
            <button type="button" class="filters__active--button">
              <span class="filters__active--link-text">Active Filter</span>
            </button>
          </li>
          <li class="advanced-search__active-filters--list-item">
            <button type="button" class="filters__active--button">
              <span class="filters__active--link-text">Active Filter</span>
            </button>
          </li>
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

  describe('getActiveFilterListItemButton()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFilterListItem: getActiveFiltersListItems()[0]
      };
    });

    afterEach(function () {
      args = null;
    });

    it('should return the active filter list item button', function () {
      expect(getActiveFilterListItemButton(args), 'should return the active filter list item button').to.deep.equal(args.activeFilterListItem.querySelector('button'));
    });
  });

  describe('createActiveFilter()', function () {
    let updateActiveFiltersCountSpy = null;
    let args = null;
    let originalCount = null;
    let newListItem = null;

    beforeEach(function () {
      updateActiveFiltersCountSpy = sinon.spy();
      args = {
        activeFiltersList: getActiveFiltersList(),
        activeFiltersListItems: getActiveFiltersListItems(),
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

    it('should create a button element inside the list item', function () {
      expect(newListItem().querySelector('button'), 'should create a button element inside the list item').to.exist;
    });

    it('should add a class to the button', function () {
      expect(newListItem().querySelector('button').classList.contains('filters__active--button'), 'should add a class to the button').to.be.true;
    });

    it('should create a span element inside the button', function () {
      expect(newListItem().querySelector('button span'), 'should create a span element inside the button').to.exist;
    });

    it('should add a class to the span', function () {
      expect(newListItem().querySelector('button span').classList.contains('filters__active--link-text'), 'should add a class to the span').to.be.true;
    });

    it('should set the span text content to the label', function () {
      expect(newListItem().querySelector('button span').textContent, 'should set the span text content to the label').to.equal(args.label);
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

  describe('handleRemoveActiveFilter()', function () {
    let removeActiveFilterListItemSpy = null;
    let updateActiveFiltersCountSpy = null;
    let toggleActiveFiltersSpy = null;
    let args = null;

    beforeEach(function () {
      removeActiveFilterListItemSpy = sinon.spy();
      updateActiveFiltersCountSpy = sinon.spy();
      toggleActiveFiltersSpy = sinon.spy();
      const [activeFilterListItem] = getActiveFiltersListItems();
      args = {
        activeFilterListItem,
        button: getActiveFilterListItemButton({ activeFilterListItem }),
        removeActiveFilterListItemElement: removeActiveFilterListItemSpy,
        toggleActiveFiltersSection: toggleActiveFiltersSpy,
        updateCount: updateActiveFiltersCountSpy
      };

      // Call the function
      handleRemoveActiveFilter(args);
    });

    afterEach(function () {
      removeActiveFilterListItemSpy = null;
      updateActiveFiltersCountSpy = null;
      toggleActiveFiltersSpy = null;
      args = null;
    });

    describe('when the button is not clicked', function () {
      it('should not have called `removeActiveFilterListItem`', function () {
        expect(removeActiveFilterListItemSpy.called, 'should not have called `removeActiveFilterListItem`').to.be.false;
      });

      it('should not have called `updateActiveFiltersCount`', function () {
        expect(updateActiveFiltersCountSpy.called, 'should not have called `updateActiveFiltersCount`').to.be.false;
      });

      it('should not have called `toggleActiveFilters`', function () {
        expect(toggleActiveFiltersSpy.called, 'should not have called `toggleActiveFilters`').to.be.false;
      });
    });

    describe('when the button is clicked', function () {
      beforeEach(function () {
        args.button.click();
      });

      it('should have called `removeActiveFilterListItem` with the correct arguments', function () {
        expect(removeActiveFilterListItemSpy.calledOnceWithExactly({ activeFilterListItem: args.activeFilterListItem }), 'should have called `removeActiveFilterListItem` with the correct arguments').to.be.true;
      });

      it('should have called `updateActiveFiltersCount` with the correct arguments', function () {
        expect(updateActiveFiltersCountSpy.calledOnceWithExactly({ count: getActiveFiltersListItems().length }), 'should have called `updateActiveFiltersCount` with the correct arguments').to.be.true;
      });

      it('should have called `toggleActiveFilters` with the correct arguments', function () {
        expect(toggleActiveFiltersSpy.calledOnceWithExactly({ hide: getActiveFiltersListItems().length === 0 }), 'should have called `toggleActiveFilters` with the correct arguments').to.be.true;
      });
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
