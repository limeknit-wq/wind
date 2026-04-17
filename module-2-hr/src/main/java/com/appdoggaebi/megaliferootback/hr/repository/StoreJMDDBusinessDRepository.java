package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreJMDDBusinessD;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface StoreJMDDBusinessDRepository extends JpaRepository<StoreJMDDBusinessD, StoreJMDDBusinessD.Id> {

    List<StoreJMDDBusinessD> findBySerialNumberIn(Collection<Integer> serialNumbers);
}
