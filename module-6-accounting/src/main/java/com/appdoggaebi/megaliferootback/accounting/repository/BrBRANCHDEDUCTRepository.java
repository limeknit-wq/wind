package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHDEDUCT;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BrBRANCHDEDUCTRepository extends JpaRepository<BrBRANCHDEDUCT, BrBRANCHDEDUCT.Id> {

    List<BrBRANCHDEDUCT> findByAccyymm(String accyymm);

    List<BrBRANCHDEDUCT> findByAccyymmAndCdDept(String accyymm, String cdDept);
}
