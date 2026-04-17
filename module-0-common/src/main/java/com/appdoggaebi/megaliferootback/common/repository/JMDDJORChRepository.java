package com.appdoggaebi.megaliferootback.common.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.JMDDJORCh;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface JMDDJORChRepository extends JpaRepository<JMDDJORCh, JMDDJORCh.Id> {

    List<JMDDJORCh> findByStoreCode(String storeCode);

    List<JMDDJORCh> findByStoreCodeIn(Collection<String> storeCodes);
}
