import {
  clearAllActiveFilters,
  getActiveFiltersClearAllButton,
  getActiveFiltersCount,
  getActiveFiltersHeader,
  handleClearAllActiveFilters,
  initializeActiveFiltersHeader,
  updateActiveFiltersCount
} from '../../../../../assets/scripts/advanced/partials/active-filters/_header.js';
import { expect } from 'chai';
import { getActiveFilters } from '../../../../../assets/scripts/advanced/partials/_active-filters.js';
import sinon from 'sinon';

describe('active filters header', function () {
  let getHeader = null;
  let getListItems = null;

  beforeEach(function () {
    // Apply HTML to the body
    document.body.innerHTML = `
      <div class="advanced-search__active-filters">
        <div class="advanced-search__active-filters--header">
          <span class="advanced-search__active-filters--header-count">(#)</span>
          <button class="advanced-search__active-filters--header-clear"></button>
        </div>
        <ul class="advanced-search__active-filters--list">
          <li class="advanced-search__active-filters--list-item"></li>
          <li class="advanced-search__active-filters--list-item"></li>
          <li class="advanced-search__active-filters--list-item"></li>
        </ul>
      </div>
    `;

    getHeader = () => {
      return document.querySelector('.advanced-search__active-filters--header');
    };

    getListItems = () => {
      return document.querySelectorAll('.advanced-search__active-filters--list-item');
    };
  });

  afterEach(function () {
    getHeader = null;
    getListItems = null;
  });

  describe('getActiveFiltersHeader()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFilters: getActiveFilters()
      };
    });

    afterEach(function () {
      args = null;
    });

    it('should return the active filters header', function () {
      expect(getActiveFiltersHeader(args), 'should return the active filters header').to.deep.equal(args.activeFilters.querySelector('.advanced-search__active-filters--header'));
    });
  });

  describe('getActiveFiltersCount()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFiltersHeader: getHeader()
      };
    });

    afterEach(function () {
      args = null;
    });

    it('should return the active filters count', function () {
      expect(getActiveFiltersCount(args), 'should return the active filters count').to.equal(
        args.activeFiltersHeader.querySelector('.advanced-search__active-filters--header-count')
      );
    });
  });

  describe('updateActiveFiltersCount()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFiltersCount: getActiveFiltersCount({ activeFiltersHeader: getHeader() }),
        count: 1337
      };

      // Check that the active filters count is initially set to (#)
      expect(args.activeFiltersCount.textContent, 'should initially set the active filters count to (#)').to.equal('(#)');

      // Call the function
      updateActiveFiltersCount(args);
    });

    afterEach(function () {
      args = null;
    });

    it('should update the active filters count', function () {
      expect(args.activeFiltersCount.textContent, 'should update the active filters count').to.equal(`(${args.count})`);
    });
  });

  describe('getActiveFiltersClearAllButton()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFiltersHeader: getHeader()
      };
    });

    afterEach(function () {
      args = null;
    });

    it('should return the active filters clear all button', function () {
      expect(getActiveFiltersClearAllButton(args), 'should return the active filters clear all button').to.equal(
        document.querySelector('.advanced-search__active-filters--header-clear')
      );
    });
  });

  describe('clearAllActiveFilters()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFiltersListItems: getListItems()
      };

      // Check that the active filters list items are initially present
      expect(getListItems().length, 'should initially have active filters').to.be.greaterThan(0);

      // Call the function
      clearAllActiveFilters(args);
    });

    afterEach(function () {
      args = null;
    });

    it('should remove all active filters', function () {
      expect(
        getListItems().length,
        'should remove all active filters'
      ).to.equal(0);
    });
  });

  describe('handleClearAllActiveFilters()', function () {
    let clearAllActiveFiltersSpy = null;
    let toggleActiveFiltersSpy = null;
    let updateActiveFiltersCountSpy = null;
    let args = null;

    beforeEach(function () {
      clearAllActiveFiltersSpy = sinon.spy();
      toggleActiveFiltersSpy = sinon.spy();
      updateActiveFiltersCountSpy = sinon.spy();
      args = {
        clearActiveFilters: clearAllActiveFiltersSpy,
        clearAllActiveFiltersButton: getActiveFiltersClearAllButton(),
        toggleActiveFiltersSection: toggleActiveFiltersSpy,
        updateCount: updateActiveFiltersCountSpy
      };

      // Call the function
      handleClearAllActiveFilters(args);
    });

    afterEach(function () {
      clearAllActiveFiltersSpy = null;
      toggleActiveFiltersSpy = null;
      updateActiveFiltersCountSpy = null;
      args = null;
    });

    describe('clear all button not clicked', function () {
      it('should not call `clearAllActiveFilters` when the clear all button is not clicked', function () {
        expect(clearAllActiveFiltersSpy.notCalled, 'should not call `clearAllActiveFilters` when the clear all button is not clicked').to.be.true;
      });

      it('should not call `updateActiveFiltersCount` when the clear all button is not clicked', function () {
        expect(updateActiveFiltersCountSpy.notCalled, 'should not call `updateActiveFiltersCount` when the clear all button is not clicked').to.be.true;
      });

      it('should not call `toggleActiveFilters` when the clear all button is not clicked', function () {
        expect(toggleActiveFiltersSpy.notCalled, 'should not call `toggleActiveFilters` when the clear all button is not clicked').to.be.true;
      });
    });

    describe('clear all button clicked', function () {
      beforeEach(function () {
        args.clearAllActiveFiltersButton.click();
      });

      it('should call `clearAllActiveFilters` with the correct arguments when the clear all button is clicked', function () {
        expect(clearAllActiveFiltersSpy.calledOnceWithExactly(), 'should call `clearAllActiveFilters` when the clear all button is clicked').to.be.true;
      });

      it('should call `updateActiveFiltersCount` with a count of 0 when the clear all button is clicked', function () {
        expect(updateActiveFiltersCountSpy.calledOnceWithExactly({ count: 0 }), 'should call `updateActiveFiltersCount` with a count of 0 when the clear all button is clicked').to.be.true;
      });

      it('should call `toggleActiveFilters` with `hide: true` when the clear all button is clicked', function () {
        expect(toggleActiveFiltersSpy.calledOnceWithExactly({ hide: true }), 'should call `toggleActiveFilters` with `hide: true` when the clear all button is clicked').to.be.true;
      });
    });
  });

  describe('initializeActiveFiltersHeader()', function () {
    let updateActiveFiltersCountSpy = null;
    let handleClearAllActiveFiltersSpy = null;
    let args = null;

    beforeEach(function () {
      updateActiveFiltersCountSpy = sinon.spy();
      handleClearAllActiveFiltersSpy = sinon.spy();
      args = {
        initializeActiveFilterCount: updateActiveFiltersCountSpy,
        initializeClearAllActiveFilters: handleClearAllActiveFiltersSpy
      };

      // Call the function
      initializeActiveFiltersHeader(args);
    });

    afterEach(function () {
      updateActiveFiltersCountSpy = null;
      handleClearAllActiveFiltersSpy = null;
      args = null;
    });

    it('should call `updateActiveFiltersCount` with the correct arguments', function () {
      expect(updateActiveFiltersCountSpy.calledOnceWithExactly(), 'should call `updateActiveFiltersCount` with the correct arguments').to.be.true;
    });

    it('should call `handleClearAllActiveFilters` with the correct arguments', function () {
      expect(handleClearAllActiveFiltersSpy.calledOnceWithExactly(), 'should call `handleClearAllActiveFilters` with the correct arguments').to.be.true;
    });
  });
});
