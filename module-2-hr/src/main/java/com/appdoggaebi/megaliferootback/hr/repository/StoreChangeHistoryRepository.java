package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface StoreChangeHistoryRepository
        extends JpaRepository<StoreChangeHistory, StoreChangeHistory.Id> {

    List<StoreChangeHistory> findByStoreCodeOrderByColUnnamedAsc(String storeCode);
}
