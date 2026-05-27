
-- =============================================
-- Author:		김정기
-- Create date: 2019.02.19
-- DescriptiON:	협회심사신청리스트 조회

-- exec P_AssociationAuditorList_조회 '0000000001','201903'
-- =============================================
CREATE PROCEDURE [dbo].[P_AssociationAuditorList_조회]
	  @점포코드		VARCHAR(10)	= ''
	, @기준년월		VARCHAR(6)	= ''
	, @전체여부     varchar(1) = ''
	, @재직구분     varchar(2)=''
AS
BEGIN
	
	SET NOCOUNT ON;

	if isnull(@재직구분,'') = '' 
	   set @재직구분 = '00'

	/* 
----------  협회모집경력Data

 1. 대상자
    위촉, 재위촉, 활동중지, 영업중지  =>  등록여부(협회등록여부) : 'Y'
    해촉, 미위촉퇴사, 위촉취소        =>  등록여부 : 'N'

 2. 수당환수여부 : 등록여부가 'N' 모두 대상 ( 있으면 'Y' 없으면 'N' , 100만원이상만 기준임,  등록여부가 'Y' 인사람은 '' 공란으로 )

    보증보험가입여부 : 모두 대상이며, 현금예탁/예금질권/근저당설정/분급적용 => 'N' 이고, 나머지 'Y' 인데, 
                       -- (x)등록여부가 'N' 사람은 무조건 'N' 으로.

    보증보험청구여부 : 등록여부가 'N' 모두 대상,  여기에 건 있으면, 'Y' 없으면 'N'

    위촉일자 : 미위촉퇴사, 위촉취소는 공란으로, 나머지는 위촉일자 넣어줄것.

*/ 

	SELECT	A.본부명
			,A.지점명
			,A.사원코드
			,A.사원명
			,A.협회고유번호
			, CASE WHEN A.재직상세 IN ('106','107') THEN '' ELSE A.위촉일자 END AS 위촉일자
			
			,CASE WHEN (A.재직상세 in ('105','106','107')) THEN 
			            case when E.CNT > 0  then 'Y' else 'N' end
				  ELSE ''
				  END  AS  수당환수여부

			,CASE WHEN B.CNT > 0 
				  THEN 'N' 
				  ELSE 'Y' 
				  END 보증보험가입여부

           ,CASE WHEN (A.재직상세 in ('105','106','107')) THEN 
			           case when (D.CNT IS NULL OR D.CNT < 0) then 'N' else 'Y' end
				  ELSE ''
				  END  AS  보증보험청구대상  ,A.재직상세
          , A.해촉일자 

	into  #tmp_결과

	FROM	사원마스터V AS A    
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		A.직상점포코드 = DT.점포코드
	
	LEFT OUTER JOIN 
			(SELECT	사원코드,  COUNT(*) AS CNT FROM 사원_FP입보관리  
			 WHERE	심사상태 = 'S02'
			   AND  가입방식 IN ('I','O','G','R')  -- 현금예탁/예금질권/근저당설정/분급적용
			 GROUP BY 사원코드 ) AS B 
			 ON A.사원코드 = B.사원코드
	LEFT OUTER JOIN 
			(SELECT	사원코드, COUNT(*) CNT FROM	사원_FP입보관리_보증보험청구 
			 WHERE	보상완료일 IS NULL 
			 GROUP BY 사원코드 ) AS D 
			 ON A.사원코드 = D.사원코드
	LEFT OUTER JOIN 
			(SELECT	사원코드
					, COUNT(*) AS CNT 
			 FROM	PAY_미환수마스터 AS BB 
			 WHERE	BB.지급년월 = ( SELECT MAX(지급년월) 
									  FROM	 PAY_미환수마스터
									  WHERE	 사원코드 = BB.사원코드)
									  AND	 당월금액 >= 1000000  GROUP BY 사원코드) AS E   -- 100만이상.
									  ON	 A.사원코드 = D.사원코드
	--		--(SELECT	사원코드
	--		--		, COUNT(*) AS CNT 
	--		-- FROM	PAY_미환수마스터 AS BB 
	--		-- WHERE	BB.미환수일자 = ( SELECT MAX(미환수일자) 
	--		--						  FROM	 PAY_미환수마스터
	--		--						  WHERE	 사원코드 = BB.사원코드)
	--		--						  AND	 당일금액 <> 0  GROUP BY 사원코드) AS E 
	--		--						  ON	 A.사원코드 = D.사원코드
	WHERE	case when @전체여부 = '1' then '1' else LEFT(A.위촉일자,6) end =
	           case when @전체여부 ='1' then '1' else  @기준년월 end 
     -- and  A.재직상세 in ('101','102','103','104','105','106','107')  -- 위촉(101),재위촉(102), 활동중지(103),영업중지(104), // 105:해촉, 106:미위촉퇴사,107:위촉취소
	 
 --  협회심사신청 대상자 => 해촉, 미위촉퇴사, 위촉취소

  if @재직구분 = '00'
      select * from #tmp_결과 
	   where  재직상세 in ('101','102','103','104','105','106','107') 

  if @재직구분 = '01'  -- 위촉자..
      select * from #tmp_결과
	   where 재직상세 in  ('101','102','103','104')

  if @재직구분 = '02'  -- 해촉자...
      select * from #tmp_결과
	   where 재직상세 in  ('105','106','107') 
 
  if @재직구분 = '03'  -- 후보자...
      select * from #tmp_결과
	   where 재직상세 in  ( '108') 

END 
