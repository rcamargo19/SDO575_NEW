import { LightningElement } from "lwc";
import getConfig from "@salesforce/apex/AccountTableController.getConfig";
import getAccounts from "@salesforce/apex/AccountTableController.getAccounts";

const COLUMNS = [
  { label: "Name", fieldName: "Name", type: "text" },
  { label: "Type", fieldName: "Type", type: "text" },
  { label: "Industry", fieldName: "Industry", type: "text" },
  { label: "Phone", fieldName: "Phone", type: "phone" },
  { label: "Billing City", fieldName: "BillingCity", type: "text" }
];

export default class AccountTable extends LightningElement {
  columns = COLUMNS;
  rows = [];
  orgDomain;
  pageSize;
  hasMore = false;
  isLoading = false;
  errorMessage;

  connectedCallback() {
    this.refresh();
  }

  get hasDomain() {
    return !!this.orgDomain;
  }

  get isQueryMoreDisabled() {
    return this.isLoading || !this.hasMore;
  }

  get hasRows() {
    return this.rows.length > 0;
  }

  get showEmptyState() {
    return !this.isLoading && !this.errorMessage && !this.hasRows;
  }

  async refresh() {
    this.isLoading = true;
    this.errorMessage = undefined;
    try {
      const config = await getConfig();
      this.orgDomain = config.orgDomain;
      this.pageSize = config.numberOfRows;
      const page = await getAccounts({
        pageSize: this.pageSize,
        lastName: null,
        lastId: null
      });
      this.rows = page.rows;
      this.hasMore = page.hasMore;
    } catch (error) {
      this.rows = [];
      this.hasMore = false;
      this.errorMessage = this.reduceError(error);
    } finally {
      this.isLoading = false;
    }
  }

  async handleQueryMore() {
    if (this.isQueryMoreDisabled) {
      return;
    }
    this.isLoading = true;
    this.errorMessage = undefined;
    try {
      const last = this.rows[this.rows.length - 1];
      const page = await getAccounts({
        pageSize: this.pageSize,
        lastName: last.Name,
        lastId: last.Id
      });
      this.rows = [...this.rows, ...page.rows];
      this.hasMore = page.hasMore;
    } catch (error) {
      this.errorMessage = this.reduceError(error);
    } finally {
      this.isLoading = false;
    }
  }

  handleRefresh() {
    this.refresh();
  }

  reduceError(error) {
    return (
      (error && error.body && error.body.message) ||
      (error && error.message) ||
      "Unknown error"
    );
  }
}
