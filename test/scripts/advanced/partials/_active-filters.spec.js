import {
  getActiveFilters,
  initializeActiveFilters,
  toggleActiveFilters
} from '../../../../assets/scripts/advanced/partials/_active-filters.js';
import { expect } from 'chai';
import sinon from 'sinon';

describe('active filters', function () {
  beforeEach(function () {
    // Apply HTML to the body
    document.body.innerHTML = `
      <div class="advanced-search__active-filters" style="display: none;"></div>
    `;
  });

  describe('getActiveFilters()', function () {
    it('should return the active filters section', function () {
      expect(getActiveFilters()).to.equal(document.querySelector('.advanced-search__active-filters'));
    });
  });

  describe('toggleActiveFilters()', function () {
    let args = null;

    beforeEach(function () {
      args = {
        activeFilters: getActiveFilters(),
        hide: false
      };

      // Check that the active filters section is hidden by default
      expect(args.activeFilters.style.display, 'The active filters section should be hidden').to.equal('none');

      // Call the function
      toggleActiveFilters(args);
    });

    afterEach(function () {
      args = null;
    });

    it('should remove the `style` attribute when showing the active filters section', function () {
      expect(args.activeFilters.hasAttribute('style'), 'The `style` attribute should have been removed').to.be.false;
    });

    it('should hide the active filters section by default', function () {
      // Change the `hide` argument to `true`
      args.hide = true;

      // Call the function again
      toggleActiveFilters(args);

      expect(getActiveFilters().style.display, 'The active filters section should be hidden').to.equal('none');
    });
  });

  describe('initializeActiveFilters()', function () {
    let initializeHeaderSpy = null;
    let initializeListSpy = null;
    let args = null;

    beforeEach(function () {
      initializeHeaderSpy = sinon.spy();
      initializeListSpy = sinon.spy();
      args = {
        initializeHeader: initializeHeaderSpy,
        initializeList: initializeListSpy
      };

      // Call the function
      initializeActiveFilters(args);
    });

    afterEach(function () {
      initializeHeaderSpy = null;
      initializeListSpy = null;
      args = null;
    });

    it('should call `initializeHeader` with the correct arguments', function () {
      expect(initializeHeaderSpy.calledOnceWithExactly(), '`initializeHeader` should have been called with the correct arguments').to.be.true;
    });

    it('should call `initializeList` with the correct arguments', function () {
      expect(initializeListSpy.calledOnceWithExactly(), '`initializeList` should have been called with the correct arguments').to.be.true;
    });
  });
});
