


-- 신전산 MegaNet 반영 완료

CREATE view [dbo].[직급변경이력V]
as

SELECT A.일련번호, 
       A.사원코드, B.사원명, A.시작일자, A.종료일자, A.재직구분, A.직급코드, LTRIM(RTRIM(C.NM_CODE)) AS 직급명, A.변경구분, 
       (CASE WHEN A.등록사원코드 IN ('130001','system','ADMIN','adm1n') 
	         THEN '관리자' 
			 ELSE (SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE 사원코드 = A.등록사원코드) 
			 END) AS 등록자,
	   A.비고, CONVERT(VARCHAR(10),A.등록일자,112) 시스템일자
  FROM 사원_직급변경이력 A (NOLOCK)
       INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
       INNER JOIN SY_HRCODE C (NOLOCK) ON A.직급코드 = C.CD_CODE AND C.CL_CODE = 'IS10'

