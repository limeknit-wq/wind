package com.appdoggaebi.megaliferootback.fc.maps.address.dto;

import java.util.List;

public class AddressSearchResult {

    private int totalCount;
    private int currentPage;
    private int countPerPage;
    private List<AddressItem> items;
    private String errorMessage;

    public int getTotalCount() { return totalCount; }
    public void setTotalCount(int totalCount) { this.totalCount = totalCount; }

    public int getCurrentPage() { return currentPage; }
    public void setCurrentPage(int currentPage) { this.currentPage = currentPage; }

    public int getCountPerPage() { return countPerPage; }
    public void setCountPerPage(int countPerPage) { this.countPerPage = countPerPage; }

    public List<AddressItem> getItems() { return items; }
    public void setItems(List<AddressItem> items) { this.items = items; }

    public String getErrorMessage() { return errorMessage; }
    public void setErrorMessage(String errorMessage) { this.errorMessage = errorMessage; }
}
