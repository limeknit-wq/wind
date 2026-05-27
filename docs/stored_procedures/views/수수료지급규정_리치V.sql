
-- 신전산 MegaNet 반영 완료

CREATE view [dbo].[수수료지급규정_리치V]
as

SELECT a.마감월, a.보험사코드, 
       LTRIM(RTRIM(B.NM_CODE)) AS 보험사명, 
	   (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분,
       a.상품구분 as 상품종류, a.직급, 
       a.시작일자, a.종료일자, a.지급타입, a.SEQ, 
       a.회차1,  a.회차2,  a.회차3,  a.회차4,  a.회차5,  a.회차6,  a.회차7,  a.회차8,  a.회차9,  a.회차10, 
	   a.회차11, a.회차12, a.회차13, a.회차14, a.회차15, a.회차16, a.회차17, a.회차18, a.회차19, a.회차20, 
	   a.회차21, a.회차22, a.회차23, a.회차24, a.회차25, a.회차26, a.회차27, a.회차28, a.회차29, a.회차30, 
	   a.회차31, a.회차32, a.회차33, a.회차34, a.회차35, a.회차36, a.회차37, a.회차38, a.회차39, a.회차40, 
	   a.회차41, a.회차42, a.회차43, a.회차44, a.회차45, a.회차46, a.회차47, a.회차48, a.회차49, a.회차50, 
	   a.회차51, a.회차52, a.회차53, a.회차54, a.회차55, a.회차56, a.회차57, a.회차58, a.회차59, a.회차60
  FROM 수수료지급규정_리치 a
       LEFT OUTER JOIN SY_HRCODE B (NOLOCK) ON a.보험사코드 = B.CD_CODE
	                 AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
 
