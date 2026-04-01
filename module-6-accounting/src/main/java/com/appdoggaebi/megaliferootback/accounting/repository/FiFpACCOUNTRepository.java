package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFpACCOUNT;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FiFpACCOUNTRepository extends JpaRepository<FiFpACCOUNT, String> {

    List<FiFpACCOUNT> findByAcctargetyn(String acctargetyn);

    List<FiFpACCOUNT> findByDivtargetyn(String divtargetyn);
}
