package com.appdoggaebi.megaliferootback.stats.controller.dto;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

final class StatsDtoTestSupport {

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();

    private StatsDtoTestSupport() {
    }

    static JsonNode tree(Object value) {
        try {
            return OBJECT_MAPPER.readTree(OBJECT_MAPPER.writeValueAsString(value));
        } catch (JsonProcessingException e) {
            throw new AssertionError("Failed to serialize test value", e);
        }
    }
}
