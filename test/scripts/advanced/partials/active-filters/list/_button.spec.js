import {
  createActiveFilterButton,
  getActiveFilterListItemButton,
  handleRemoveActiveFilter
} from '../../../../../../assets/scripts/advanced/partials/active-filters/list/_button.js';
import { getActiveFiltersList, getActiveFiltersListItems } from '../../../../../../assets/scripts/advanced/partials/active-filters/_list.js';
import { expect } from 'chai';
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

  describe('getActiveFilterListItemButton()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFilterListItem: getActiveFiltersListItems({ activeFiltersList: getActiveFiltersList() })[0]
      };
    });

    afterEach(function () {
      args = null;
    });

    it('should return the active filter list item button', function () {
      expect(getActiveFilterListItemButton(args), 'should return the active filter list item button').to.deep.equal(args.activeFilterListItem.querySelector('button'));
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
      const [activeFilterListItem] = getActiveFiltersListItems({ activeFiltersList: getActiveFiltersList() });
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
        expect(updateActiveFiltersCountSpy.calledOnceWithExactly({ count: getActiveFiltersListItems({ activeFiltersList: getActiveFiltersList() }).length }), 'should have called `updateActiveFiltersCount` with the correct arguments').to.be.true;
      });

      it('should have called `toggleActiveFilters` with the correct arguments', function () {
        expect(toggleActiveFiltersSpy.calledOnceWithExactly({ hide: getActiveFiltersListItems().length === 0 }), 'should have called `toggleActiveFilters` with the correct arguments').to.be.true;
      });
    });
  });

  describe('createActiveFilterButton()', function () {
    let handleRemoveActiveFilterSpy = null;
    let args = null;

    beforeEach(function () {
      handleRemoveActiveFilterSpy = sinon.spy();
      args = {
        handleRemoveActiveFilterButton: handleRemoveActiveFilterSpy,
        label: 'Active Filter'
      };
    });

    afterEach(function () {
      handleRemoveActiveFilterSpy = null;
      args = null;
    });

    it('should create a button element', function () {
      expect(createActiveFilterButton(args).tagName, 'should create a button element').to.equal('BUTTON');
    });

    it('should add a class to the button', function () {
      expect(createActiveFilterButton(args).classList.contains('filters__active--button'), 'should add a class to the button').to.be.true;
    });

    it('should create a span element inside the button', function () {
      expect(createActiveFilterButton(args).querySelector('span'), 'should create a span element inside the button').to.exist;
    });

    it('should add a class to the span', function () {
      expect(createActiveFilterButton(args).querySelector('span').classList.contains('filters__active--link-text'), 'should add a class to the span').to.be.true;
    });

    it('should set the span text content to the label', function () {
      expect(createActiveFilterButton(args).querySelector('span').textContent, 'should set the span text content to the label').to.equal(args.label);
    });

    it('should call `handleRemoveActiveFilter` with the correct arguments', function () {
      // Call the function
      const button = createActiveFilterButton(args);
      // Check that `handleRemoveActiveFilter` was called with the correct arguments
      expect(handleRemoveActiveFilterSpy.calledOnceWithExactly({ button }), 'should call `handleRemoveActiveFilter` with the correct arguments').to.be.true;
    });
  });
});
