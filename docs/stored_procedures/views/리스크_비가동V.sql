/* View 생성..*/
CREATE VIEW dbo.리스크_비가동V
AS
SELECT  a.기준년월, a.관련사원코드, a.비가동_3개월, a.비가동_3개월사유, a.비가동_6개월, a.비가동_6개월의견, a.진행상태, a.인사유의자여부, a.사유등록, a.가동건수_당월, 
               a.가동건수_M1, a.가동건수_M2, a.가동건수_M3, a.가동건수_M4, a.가동건수_M5, a.가동건수_M6, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자, hu.사업단명, hu.사업단, 
               hu.본부명, hu.본부, hu.지점명, hu.지점, hu.사원명, hu.입사일자, hu.퇴직일자, hu.직상점포코드, a.비가동_3개월결정, a.비가동_6개월결정, hu.재직구분명
FROM     dbo.리스크_비가동 AS a WITH (nolock) LEFT OUTER JOIN
               dbo.사원마스터V AS hu WITH (nolock) ON a.관련사원코드 = hu.사원코드
