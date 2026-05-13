package com.appdoggaebi.megaliferootback.fc.payment.repository;

import com.appdoggaebi.megaliferootback.fc.payment.domain.FcWebhookHistory;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FcWebhookHistoryRepository extends JpaRepository<FcWebhookHistory, Long> {

    boolean existsByTransmissionId(String transmissionId);
}
