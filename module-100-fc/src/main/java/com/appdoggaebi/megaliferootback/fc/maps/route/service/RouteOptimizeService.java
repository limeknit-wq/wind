package com.appdoggaebi.megaliferootback.fc.maps.route.service;

import com.appdoggaebi.megaliferootback.fc.maps.client.TmapClient;
import com.appdoggaebi.megaliferootback.fc.maps.route.dto.Coord;
import com.appdoggaebi.megaliferootback.fc.maps.route.dto.RouteOptimizeRequest;
import com.appdoggaebi.megaliferootback.fc.maps.route.dto.RouteOptimizeResult;
import com.appdoggaebi.megaliferootback.fc.maps.route.dto.Waypoint;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

@Service
public class RouteOptimizeService {

    private final TmapClient tmapClient;

    // open TSP 케이스(각 경유지를 끝점으로 N회 호출)를 병렬 처리하는 풀.
    // cached + daemon — 사용 안 할 땐 idle 스레드 회수, JVM 종료 막지 않음.
    private final ExecutorService tmapPool = Executors.newCachedThreadPool(r -> {
        Thread t = new Thread(r, "route-optimize-worker");
        t.setDaemon(true);
        return t;
    });

    public RouteOptimizeService(TmapClient tmapClient) {
        this.tmapClient = tmapClient;
    }

    public RouteOptimizeResult optimize(RouteOptimizeRequest req) {
        validate(req);
        Coord start = req.getStart();
        int viaTime = req.getStopoverSeconds() != null ? Math.max(0, req.getStopoverSeconds()) : 0;
        List<Waypoint> waypoints = req.getWaypoints();

        // 1) 도착지 명시 → closed TSP 한 번 호출
        if (req.getEnd() != null) {
            Map<String, Object> body = buildBody(start, req.getEnd(), waypoints, viaTime);
            Map<String, Object> raw = tmapClient.optimizeRoute(waypoints.size(), body);
            return parseResponse(raw, waypoints, false);
        }

        // 2) 도착지 미지정 (open TSP)
        // 경유지 1개면 closed-with-trim 으로 단순 처리 (viaPoints 0 호출 회피)
        if (waypoints.size() == 1) {
            Map<String, Object> body = buildBody(start, start, waypoints, viaTime);
            Map<String, Object> raw = tmapClient.optimizeRoute(1, body);
            return parseResponse(raw, waypoints, true);
        }

        // 경유지 2개 이상 → 각 경유지를 끝점으로 두고 N번 호출, totalTime 최소 결과 채택 (병렬)
        List<CompletableFuture<RouteOptimizeResult>> futures = new ArrayList<>(waypoints.size());
        for (Waypoint endWp : waypoints) {
            futures.add(CompletableFuture.supplyAsync(
                    () -> tryOneCandidate(start, endWp, waypoints, viaTime), tmapPool));
        }

        RouteOptimizeResult best = null;
        int bestTime = Integer.MAX_VALUE;
        for (CompletableFuture<RouteOptimizeResult> f : futures) {
            RouteOptimizeResult r = f.join();
            if (r != null && r.getTotalTime() > 0 && r.getTotalTime() < bestTime) {
                bestTime = r.getTotalTime();
                best = r;
            }
        }
        if (best == null) {
            throw new IllegalStateException("경로 최적화 실패 — 모든 후보 호출이 실패했습니다");
        }
        return best;
    }

    /** N회 호출의 단일 시도 — 실패 시 null. */
    private RouteOptimizeResult tryOneCandidate(Coord start, Waypoint endWp,
                                                List<Waypoint> waypoints, int viaTime) {
        List<Waypoint> viaList = new ArrayList<>(waypoints);
        viaList.remove(endWp);
        Coord endCoord = new Coord();
        endCoord.setLng(endWp.getLng());
        endCoord.setLat(endWp.getLat());
        try {
            Map<String, Object> body = buildBody(start, endCoord, viaList, viaTime);
            Map<String, Object> raw = tmapClient.optimizeRoute(viaList.size(), body);
            RouteOptimizeResult r = parseResponse(raw, viaList, false);

            RouteOptimizeResult.OrderedWaypoint endOw = new RouteOptimizeResult.OrderedWaypoint();
            endOw.setId(endWp.getId());
            endOw.setName(endWp.getName());
            endOw.setLng(endWp.getLng());
            endOw.setLat(endWp.getLat());
            endOw.setOrderIndex(r.getOrderedWaypoints().size());
            r.getOrderedWaypoints().add(endOw);
            return r;
        } catch (Exception ignored) {
            return null;
        }
    }

    private Map<String, Object> buildBody(Coord start, Coord end, List<Waypoint> waypoints, int viaTime) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("reqCoordType", "WGS84GEO");
        body.put("resCoordType", "WGS84GEO");
        body.put("startName", "출발지");
        body.put("startX", String.valueOf(start.getLng()));
        body.put("startY", String.valueOf(start.getLat()));
        body.put("startTime", java.time.LocalDateTime.now().format(
                java.time.format.DateTimeFormatter.ofPattern("yyyyMMddHHmm")));
        body.put("endName", "도착지");
        body.put("endX", String.valueOf(end.getLng()));
        body.put("endY", String.valueOf(end.getLat()));
        body.put("searchOption", "0");

        List<Map<String, Object>> viaPoints = new ArrayList<>();
        for (Waypoint w : waypoints) {
            Map<String, Object> v = new LinkedHashMap<>();
            v.put("viaPointId", w.getId());
            v.put("viaPointName", w.getName() != null ? w.getName() : w.getId());
            v.put("viaX", String.valueOf(w.getLng()));
            v.put("viaY", String.valueOf(w.getLat()));
            if (viaTime > 0) v.put("viaTime", viaTime);
            viaPoints.add(v);
        }
        body.put("viaPoints", viaPoints);
        return body;
    }

    private void validate(RouteOptimizeRequest req) {
        if (req == null || req.getStart() == null) {
            throw new IllegalArgumentException("출발지(start) 필수");
        }
        if (req.getWaypoints() == null || req.getWaypoints().isEmpty()) {
            throw new IllegalArgumentException("경유지(waypoints) 1개 이상 필요");
        }
        if (req.getWaypoints().size() > 20) {
            throw new IllegalArgumentException("경유지는 최대 20개");
        }
    }

    private RouteOptimizeResult parseResponse(Map<String, Object> raw, List<Waypoint> origWaypoints, boolean openEnd) {
        RouteOptimizeResult result = new RouteOptimizeResult();

        // features 안에 LineString(구간 폴리라인) + Point(경유지 위치)
        List<Map<String, Object>> features = asList(raw.get("features"));
        List<Map<String, Object>> lineSections = new ArrayList<>();
        List<RouteOptimizeResult.OrderedWaypoint> ordered = new ArrayList<>();

        Map<String, Waypoint> wpById = new LinkedHashMap<>();
        for (Waypoint w : origWaypoints) wpById.put(w.getId(), w);

        if (features != null) {
            for (Map<String, Object> f : features) {
                Map<String, Object> geom = asMap(f.get("geometry"));
                Map<String, Object> props = asMap(f.get("properties"));
                if (geom == null) continue;
                String type = asString(geom.get("type"));
                if ("LineString".equals(type)) {
                    lineSections.add(f); // 순서대로: start→via1, via1→via2, ..., viaN→end
                } else if ("Point".equals(type) && props != null) {
                    Object vpId = props.get("viaPointId");
                    if (vpId == null) continue;
                    // T맵은 출발/도착에도 viaPointId 를 부여하므로 클라이언트가 보낸 경유지 id 만 통과
                    Waypoint orig = wpById.get(vpId.toString());
                    if (orig == null) continue;
                    List<Object> coords = (List<Object>) (Object) asList(geom.get("coordinates"));
                    RouteOptimizeResult.OrderedWaypoint ow = new RouteOptimizeResult.OrderedWaypoint();
                    ow.setId(vpId.toString());
                    // T맵 응답의 viaPointName 은 "[0] 강남역" 처럼 접두어 붙는 경우가 있어 원본 name 우선
                    ow.setName(orig.getName());
                    Object idx = props.get("index");
                    ow.setOrderIndex(idx != null ? parseInt(idx) : ordered.size());
                    if (coords != null && coords.size() >= 2) {
                        ow.setLng(parseDouble(coords.get(0)));
                        ow.setLat(parseDouble(coords.get(1)));
                    }
                    ordered.add(ow);
                }
            }
        }

        ordered.sort((a, b) -> Integer.compare(a.getOrderIndex(), b.getOrderIndex()));
        // T맵 응답의 index 는 1-based + 출발지 포함이라 0-based 로 reseat
        for (int i = 0; i < ordered.size(); i++) ordered.get(i).setOrderIndex(i);

        // openEnd 면 마지막 구간(마지막 경유지 → 종착=출발지) 제거
        int useUpTo = openEnd && !lineSections.isEmpty()
                ? lineSections.size() - 1
                : lineSections.size();

        int totalDistance = 0;
        int totalTime = 0;
        List<Coord> points = new ArrayList<>();
        for (int i = 0; i < useUpTo; i++) {
            Map<String, Object> f = lineSections.get(i);
            Map<String, Object> geom = asMap(f.get("geometry"));
            Map<String, Object> props = asMap(f.get("properties"));
            if (props != null) {
                totalDistance += parseInt(props.get("distance"));
                totalTime += parseInt(props.get("time"));
            }
            if (geom != null) {
                List<List<Object>> coords = (List<List<Object>>) (Object) asList(geom.get("coordinates"));
                if (coords != null) {
                    for (List<Object> c : coords) {
                        if (c.size() >= 2) {
                            Coord p = new Coord();
                            p.setLng(parseDouble(c.get(0)));
                            p.setLat(parseDouble(c.get(1)));
                            points.add(p);
                        }
                    }
                }
            }
        }

        // closed 결과는 properties.totalDistance/totalTime 을 신뢰 (sections 합과 동일하지만 안전)
        if (!openEnd) {
            Map<String, Object> properties = asMap(raw.get("properties"));
            if (properties != null) {
                int pd = parseInt(properties.get("totalDistance"));
                int pt = parseInt(properties.get("totalTime"));
                if (pd > 0) totalDistance = pd;
                if (pt > 0) totalTime = pt;
            }
        }

        result.setTotalDistance(totalDistance);
        result.setTotalTime(totalTime);
        result.setPoints(points);
        result.setOrderedWaypoints(ordered);
        return result;
    }

    @SuppressWarnings("unchecked")
    private static Map<String, Object> asMap(Object o) {
        return o instanceof Map ? (Map<String, Object>) o : null;
    }

    @SuppressWarnings("unchecked")
    private static List<Map<String, Object>> asList(Object o) {
        return o instanceof List ? (List<Map<String, Object>>) o : null;
    }

    private static String asString(Object o) {
        return o == null ? null : o.toString();
    }

    private static int parseInt(Object o) {
        if (o == null) return 0;
        try { return Integer.parseInt(o.toString()); } catch (Exception e) {
            try { return (int) Double.parseDouble(o.toString()); } catch (Exception e2) { return 0; }
        }
    }

    private static double parseDouble(Object o) {
        if (o == null) return 0;
        try { return Double.parseDouble(o.toString()); } catch (Exception e) { return 0; }
    }
}
