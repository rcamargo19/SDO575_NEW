import { createElement } from "lwc";
import AccountTable from "c/accountTable";
import getConfig from "@salesforce/apex/AccountTableController.getConfig";
import getAccounts from "@salesforce/apex/AccountTableController.getAccounts";

jest.mock(
  "@salesforce/apex/AccountTableController.getConfig",
  () => ({ default: jest.fn() }),
  { virtual: true }
);
jest.mock(
  "@salesforce/apex/AccountTableController.getAccounts",
  () => ({ default: jest.fn() }),
  { virtual: true }
);

const flushPromises = (remaining = 10) => {
  if (remaining === 0) {
    return Promise.resolve();
  }
  return Promise.resolve().then(() => flushPromises(remaining - 1));
};

const page = (names, hasMore) => ({
  rows: names.map((name) => ({ Id: `001${name}`, Name: name })),
  hasMore
});

function mount() {
  const element = createElement("c-account-table", { is: AccountTable });
  document.body.appendChild(element);
  return element;
}

describe("c-account-table", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.resetAllMocks();
  });

  it("shows the org domain and loads the first page with the configured size", async () => {
    getConfig.mockResolvedValue({
      orgDomain: "example.my.salesforce.com",
      numberOfRows: 2
    });
    getAccounts.mockResolvedValue(page(["A", "B"], true));
    const element = mount();
    await flushPromises();

    expect(
      element.shadowRoot.querySelector('[data-id="domain"]').textContent
    ).toBe("example.my.salesforce.com");
    expect(getAccounts).toHaveBeenCalledWith({
      pageSize: 2,
      lastName: null,
      lastId: null
    });
    expect(
      element.shadowRoot.querySelector("lightning-datatable").data
    ).toHaveLength(2);
  });

  it('shows "Not configured" when the domain is empty', async () => {
    getConfig.mockResolvedValue({ orgDomain: null, numberOfRows: 10 });
    getAccounts.mockResolvedValue(page([], false));
    const element = mount();
    await flushPromises();

    expect(
      element.shadowRoot.querySelector('[data-id="domain"]').textContent
    ).toBe("Not configured");
  });

  it("appends the next page using the last row as cursor", async () => {
    getConfig.mockResolvedValue({ orgDomain: "d", numberOfRows: 2 });
    getAccounts
      .mockResolvedValueOnce(page(["A", "B"], true))
      .mockResolvedValueOnce(page(["C"], false));
    const element = mount();
    await flushPromises();

    element.shadowRoot.querySelector('[data-id="query-more"]').click();
    await flushPromises();

    expect(getAccounts).toHaveBeenLastCalledWith({
      pageSize: 2,
      lastName: "B",
      lastId: "001B"
    });
    expect(
      element.shadowRoot.querySelector("lightning-datatable").data
    ).toHaveLength(3);
    expect(
      element.shadowRoot.querySelector('[data-id="query-more"]').disabled
    ).toBe(true);
  });

  it("disables Query more when there are no more rows", async () => {
    getConfig.mockResolvedValue({ orgDomain: "d", numberOfRows: 5 });
    getAccounts.mockResolvedValue(page(["A"], false));
    const element = mount();
    await flushPromises();

    expect(
      element.shadowRoot.querySelector('[data-id="query-more"]').disabled
    ).toBe(true);
  });

  it("Refresh reloads config and resets to the first page", async () => {
    getConfig.mockResolvedValue({ orgDomain: "d", numberOfRows: 2 });
    getAccounts
      .mockResolvedValueOnce(page(["A", "B"], true))
      .mockResolvedValueOnce(page(["C"], false))
      .mockResolvedValueOnce(page(["A", "B"], true));
    const element = mount();
    await flushPromises();
    element.shadowRoot.querySelector('[data-id="query-more"]').click();
    await flushPromises();

    const refresh = element.shadowRoot.querySelector('[data-id="refresh"]');
    refresh.click();
    await flushPromises();

    expect(getConfig).toHaveBeenCalledTimes(2);
    expect(getAccounts).toHaveBeenLastCalledWith({
      pageSize: 2,
      lastName: null,
      lastId: null
    });
    expect(
      element.shadowRoot.querySelector("lightning-datatable").data
    ).toHaveLength(2);
  });

  it("shows an error message when loading fails", async () => {
    getConfig.mockResolvedValue({ orgDomain: "d", numberOfRows: 2 });
    getAccounts.mockRejectedValue({
      body: { message: "Unable to load accounts. Please try again." }
    });
    const element = mount();
    await flushPromises();

    expect(
      element.shadowRoot.querySelector('[data-id="error"]').textContent
    ).toBe("Unable to load accounts. Please try again.");
  });
});
