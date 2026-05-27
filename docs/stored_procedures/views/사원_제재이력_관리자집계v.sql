CREATE VIEW dbo.사원_제재이력_관리자집계v
AS
SELECT  a.사원코드, a.직전일년누적점수, a.총전체누적점수, a.최종처분이후누적점수, a.최종집계일자, hu.본부명, hu.지점명, hu.팀명, hu.직책, b.처분일자, b.처분결과, b.비고, 
               a.직급구분
FROM     dbo.사원_제재이력_관리자집계 AS a LEFT OUTER JOIN
               dbo.사원마스터V AS hu ON a.사원코드 = hu.사원코드 LEFT OUTER JOIN
                   (SELECT  사원코드, MAX(처분일자) AS 처분일자, MAX(처분결과) AS 처분결과, MAX(비고) AS 비고
                    FROM     dbo.사원_제재이력_관리자처분이력
                    GROUP BY 사원코드) AS b ON a.사원코드 = b.사원코드
