import {
  getActiveFiltersHeader,
  initializeActiveFiltersHeader
} from '../../../../../assets/scripts/advanced/partials/active-filters/_header.js';
import { expect } from 'chai';
import { getActiveFilters } from '../../../../../assets/scripts/advanced/partials/_active-filters.js';
import sinon from 'sinon';

describe('active filters header', function () {
  let getHeader = null;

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
  });

  afterEach(function () {
    getHeader = null;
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
      expect(getActiveFiltersHeader(args), 'should return the active filters header').to.deep.equal(getHeader());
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
