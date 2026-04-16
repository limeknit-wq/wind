package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreDPHistory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface StoreDPHistoryRepository
        extends JpaRepository<StoreDPHistory, StoreDPHistory.Id> {

    List<StoreDPHistory> findByStoreCodeOrderBySerialNumberAsc(String storeCode);
}
