import {
  getActiveFiltersCount,
  updateActiveFiltersCount
} from '../../../../../../assets/scripts/advanced/partials/active-filters/header/_count.js';
import { expect } from 'chai';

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
});
