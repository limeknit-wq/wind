package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrBRANCHYearBIZRESULT;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BrBRANCHYearBIZRESULTRepository extends JpaRepository<BrBRANCHYearBIZRESULT, BrBRANCHYearBIZRESULT.Id> {

    List<BrBRANCHYearBIZRESULT> findByAccyyyy(String accyyyy);

    List<BrBRANCHYearBIZRESULT> findByAccyyyyAndCdBranch(String accyyyy, String cdBranch);

    List<BrBRANCHYearBIZRESULT> findByCdBranch(String cdBranch);
}
