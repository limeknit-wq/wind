package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcWebhookHistory;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FcWebhookHistoryRepository extends JpaRepository<FcWebhookHistory, Long> {

    boolean existsByTransmissionId(String transmissionId);
}
