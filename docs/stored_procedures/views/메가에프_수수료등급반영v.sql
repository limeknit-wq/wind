



 -- 신전산 MegaNet 반영 완료

-- select * from 메가에프_수수료등급반영v

 CREATE view [dbo].[메가에프_수수료등급반영v]
  as
  select a.업적년월, a.사원코드,a.등록여부
         ,ISNULL(A.반영직급,'') AS 반영직급
         ,ISNULL(LTRIM(RTRIM(C.NM_CODE)),'')  AS 반영직급명칭
         ,ISNULL(A.반영직급_손보,'') AS 반영직급_손보
         ,ISNULL(LTRIM(RTRIM(F.NM_CODE)),'')  AS 반영직급_손보명

         ,ISNULL(LTRIM(RTRIM(C.STR_RELATION1)),0) AS 업적지급율

         ,ISNULL(A.가동여부,'') AS 가동여부
         ,ISNULL(LTRIM(RTRIM(D.NM_CODE)),'')  AS 가동여부명칭

         ,ISNULL(A.관리자확인,'') AS 관리자확인
         ,ISNULL(LTRIM(RTRIM(E.NM_CODE)),'')  AS 관리자확인명칭
		          
		 ,b.사원명,b.입사일자,b.위촉일자

		 ,ISNULL(b.사업단,'')    AS 본부코드
         ,ISNULL(b.사업단명,'')  AS 본부명
		 ,ISNULL(b.본부,'')      AS 지사코드
		 ,ISNULL(b.본부명,'')    AS 지사명
		 ,ISNULL(b.지점,'')      AS 지점코드
		 ,ISNULL(b.지점명,'')    AS 지점명

         ,a.비고,a.등록일자,a.수정일자 
    FROM 메가에프_수수료등급반영 AS A (NOLOCK)
    INNER JOIN 사원마스터V AS B (NOLOCK) ON A.사원코드 = B.사원코드 
	LEFT OUTER JOIN SY_HRCODE AS C (NOLOCK) ON C.CD_CODE = A.반영직급   AND C.CL_CODE ='IS6002' AND C.CD_CODE <> '*'  -- 인사직급별지급율
	LEFT OUTER JOIN SY_HRCODE AS D (NOLOCK) ON D.CD_CODE = A.가동여부   AND D.CL_CODE ='IS6003' AND D.CD_CODE <> '*'  -- 가동여부
	LEFT OUTER JOIN SY_HRCODE AS E (NOLOCK) ON E.CD_CODE = A.관리자확인 AND E.CL_CODE ='IS6004' AND E.CD_CODE <> '*'  -- 관리자확인
    LEFT OUTER JOIN SY_HRCODE AS F (NOLOCK) ON F.CD_CODE = A.반영직급_손보   AND F.CL_CODE ='IS6002' AND F.CD_CODE <> '*'  -- 인사직급별지급율, 항목추가 -- 2021.02.03
	

