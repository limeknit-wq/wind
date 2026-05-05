package com.appdoggaebi.megaliferootback.common.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.HuPERSON;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface HuPERSONRepository extends JpaRepository<HuPERSON, String> {

    List<HuPERSON> findByCdEmployeeIn(Collection<String> cdEmployees);
}
