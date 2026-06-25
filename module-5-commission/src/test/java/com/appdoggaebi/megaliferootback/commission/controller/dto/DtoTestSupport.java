package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.validation.Validation;
import jakarta.validation.Validator;

final class DtoTestSupport {

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();
    private static final Validator VALIDATOR = Validation.buildDefaultValidatorFactory().getValidator();

    private DtoTestSupport() {
    }

    static String json(Object value) {
        try {
            return OBJECT_MAPPER.writeValueAsString(value);
        } catch (JsonProcessingException e) {
            throw new AssertionError("Failed to serialize test value", e);
        }
    }

    static JsonNode tree(Object value) {
        try {
            return OBJECT_MAPPER.readTree(json(value));
        } catch (JsonProcessingException e) {
            throw new AssertionError("Failed to parse serialized test value", e);
        }
    }

    static <T> T readValue(String json, Class<T> type) {
        try {
            return OBJECT_MAPPER.readValue(json, type);
        } catch (JsonProcessingException e) {
            throw new AssertionError("Failed to deserialize test value", e);
        }
    }

    static Validator validator() {
        return VALIDATOR;
    }
}
