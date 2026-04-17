package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreJMDDORCh;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface StoreJMDDORChRepository extends JpaRepository<StoreJMDDORCh, Integer> {

    List<StoreJMDDORCh> findByStoreCodeIn(Collection<String> storeCodes);

    List<StoreJMDDORCh> findByStoreCode(String storeCode);
}
