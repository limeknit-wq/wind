package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AutoBGGJRepository
        extends JpaRepository<AutoBGGJ, AutoBGGJ.Id>,
                JpaSpecificationExecutor<AutoBGGJ> {

    List<AutoBGGJ> findByVehicleNumber(String vehicleNumber);

    List<AutoBGGJ> findByInsuredName(String insuredName);

    List<AutoBGGJ> findByCollectionEmployeeCode(String collectionEmployeeCode);
}
