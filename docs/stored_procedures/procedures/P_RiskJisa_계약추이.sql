/*
  리스크 - 지사관리 - 계약추이
  2018.05.02
  IC,Kim

*/
--  P_RiskJisa_계약추이 '0000000001','201803','','','0','F','F','F','F','T'
CREATE proc [dbo].[P_RiskJisa_계약추이] 
         @점포코드   varchar(10) ='',
         @업적년월   varchar(6) = '201803',
         @보험사코드 varchar(10) ='%',
		 @사원코드   varchar(10) ='',
		 @월초기준   varchar(10) = '30' ,
         @본인계약   varchar(1) = 'F',
		 @중복계약   varchar(1) = 'F',
		 @마감일임박 varchar(1) = 'F',
		 @인사유의자 varchar(1) = 'F',
		 @환수유의자 varchar(1) = 'F' 
		
as
set nocount on;

  declare @종신기준   varchar(1) = 'F' ,
		  @월초200    varchar(1) = 'F',
		  @월초500    varchar(1) = 'F'
  
    if @월초기준 ='30' 
	   set @종신기준 = 'T'
	else  
	   set @종신기준 = 'F'

	if @월초기준 ='200'
	   set @월초200 = 'T'
	else if @월초기준 ='500'
	   set @월초500 = 'T'
    else begin
	   set @월초200 = 'F'
	   set @월초500 = 'F'
	end  

	set @보험사코드 = isnull(@보험사코드,'')
	--if @보험사코드='' set @보험사코드 = '%'
	
	set @사원코드 = isnull(@사원코드,'')    
	 
	       
	select	OC.본부 as 본부코드, isnull(OC.지사,'') as 지사코드, isnull(OC.지점,'') as 지점코드, isnull(OC.팀,'') as 팀코드
			, isnull(OC.본부명,'') 본부명, isnull(OC.지사명,'') 지사명, isnull(OC.지점명,'') 지점명, isnull(OC.팀명,'') 팀명
			--, 직상점포코드
		    , OC.증권번호
			, OC.보험사코드, OC.보험사명, OC.상품명, OC.원보험료 as 보험료, OC.월납P, OC.환산보험료,OC.월납환산P 
			, OC.보종코드, OC.계약일자,OC.계약자명, OC.주피보험자 
			, OC.모집인사원코드
			, MH.사원명	  	AS 모집_사원명
	        , MH.직책		AS 모집_직책
			, case when SA.사원코드 is null then 'F' else 'T' end 인사유의자 
			, case when M4.사원코드 is null then 'F' else 'T' end 환수유의자 
			, M4.삼개월평균 
			, CD.순서3, 10 as 순서4 
    --into #tmp_결과
	from	계약_장기신계약업로드_시점별조직V OC(nolock)
	  inner join 계약마스터 CT(nolock) on OC.보험사코드 = CT.보험사코드 and OC.증권번호 = CT.증권번호 
	  INNER JOIN F_ORG_TopDown(@점포코드) CD ON OC.직상점포코드 = CD.점포코드
	  LEFT OUTER JOIN 사원마스터V			MH	WITH(NOLOCK) ON OC.모집인사원코드 = MH.사원코드			--모집인 소속
	  left outer join 사원_인사유의자관리 SA(nolock) on SA.사원코드 = OC.모집인사원코드  
	  LEFT OUTER JOIN (   --동일계약자중복건
							SELECT	모집인사원코드
							,		보험사코드
							,		계약자명
							,		계약일자
							,		COUNT(*)	AS CONTRACT_CNT
							FROM	계약_장기신계약업로드 WITH(NOLOCK)	--WITH(INDEX=IX_IS_NEWRECEIPTION_DATA2)
							WHERE	계약일자 like @업적년월 +'%'
							AND		(
									CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
									THEN '1'
									ELSE 
											CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
											THEN LEFT(보험사코드, 4)
											ELSE 보험사코드
											END
									END
									)
								=	(
									CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
									THEN '1'
									ELSE 
											CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
											THEN LEFT(@보험사코드, 4)
											ELSE @보험사코드
											END
									END
									)
							GROUP BY 모집인사원코드, 보험사코드, 계약자명, 계약일자
							HAVING COUNT(*) > 1
							)	DP	ON	OC.모집인사원코드 = DP.모집인사원코드 
							            AND OC.보험사코드 = DP.보험사코드
								        AND	OC.계약자명 = DP.계약자명 
										AND OC.계약일자 = DP.계약일자

			LEFT OUTER JOIN	(--말일 및 3일전 날짜
							SELECT	A.보험사코드
							,		A.증권번호
							,		CASE 
									WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -2, B.CONTACTDT_E) , 112)) = '1'
									THEN CONVERT(NVARCHAR, DATEADD(DAY, -4, B.CONTACTDT_E) , 112)
									WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -2, B.CONTACTDT_E) , 112)) = '7'
									THEN CONVERT(NVARCHAR, DATEADD(DAY, -3, B.CONTACTDT_E) , 112)
									ELSE CONVERT(NVARCHAR, DATEADD(DAY, -2, B.CONTACTDT_E) , 112)
									END CONTACTDT_S
							,		B.CONTACTDT_E

							FROM	계약마스터 A WITH(NOLOCK)
									INNER JOIN (
												SELECT	보험사코드
												,		증권번호
												,		CASE
														WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -1, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)) = '1'
														THEN CONVERT(NVARCHAR, DATEADD(DAY, -3, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)
														WHEN DATEPART(DW, CONVERT(NVARCHAR, DATEADD(DAY, -1, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)) = '7'
														THEN CONVERT(NVARCHAR, DATEADD(DAY, -2, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)
														ELSE CONVERT(NVARCHAR, DATEADD(DAY, -1, DATEADD(MONTH, 1, DATENAME(YEAR, 계약일자) + DATENAME(MONTH, 계약일자)+'01')) , 112)
														END CONTACTDT_E
												FROM	계약마스터
												WHERE	계약일자 like @업적년월 +'%' --BETWEEN @CONTACTDT_S AND @CONTACTDT_E
												) B
										ON	A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
							WHERE	1=1
							AND		(
									CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
									THEN '1'
									ELSE 
											CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
											THEN LEFT(A.보험사코드, 4)
											ELSE A.보험사코드
											END
									END
									)
								=	(
									CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
									THEN '1'
									ELSE 
											CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
											THEN LEFT(@보험사코드, 4)
											ELSE @보험사코드
											END
									END
									)
							)	M3	ON OC.보험사코드 = M3.보험사코드 AND OC.증권번호 = M3.증권번호

	  left outer join (  -- 환수유의자...
					   select 사원코드, 삼개월평균	   
						 from RiskJisa_업적추이 
						where 업적년월 =@업적년월 and 삼개월평균 < -2000000
				  ) M4 on OC.모집인사원코드 = M4.사원코드

	where	OC.계약일자 like @업적년월+'%'  -- between  @계약시작일자 and @계약종료일자	
	and		OC.접수상태 = '접수'
	AND		(
			CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
			THEN '1'
			ELSE 
					CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
					THEN LEFT(OC.보험사코드, 4)
					ELSE OC.보험사코드
					END
			END
			)
		=	(
			CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'
			THEN '1'
			ELSE 
					CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
					THEN LEFT(@보험사코드, 4)
					ELSE @보험사코드
					END
			END
			)
	-- 모집인본인계약 : FP본인계약(모집인 기준)
	AND		CASE WHEN @본인계약 = 'F' THEN '1'
			ELSE
					CASE
					WHEN OC.모집인사원명 = OC.계약자명 AND OC.모집인사원명 = OC.주피보험자
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @본인계약 = 'F' THEN '1'
			ELSE
					CASE
					WHEN OC.모집인사원명 = OC.계약자명 AND OC.모집인사원명 = OC.주피보험자
					THEN '1'
					ELSE '0'
					END
			END
	-- 동일자사,동일계약중복(2건이상) 
	AND		CASE WHEN @중복계약 = 'F' THEN '1'
			ELSE
					CASE
					WHEN DP.CONTRACT_CNT > 1
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @중복계약 = 'F' THEN '1'
			ELSE
					CASE
					WHEN DP.CONTRACT_CNT > 1
					THEN '1'
					ELSE '0'
					END
			END
	-- 마감일 -3일..마감3일전고위험계약
	AND		CASE WHEN @마감일임박 = 'F' THEN '1'
			ELSE
					CASE
					WHEN OC.계약일자 BETWEEN M3.CONTACTDT_S AND M3.CONTACTDT_E
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @마감일임박 = 'F' THEN '1'
			ELSE
					CASE
					WHEN OC.계약일자 BETWEEN M3.CONTACTDT_S AND M3.CONTACTDT_E
					THEN '1'
					ELSE '0'
					END
			END

	-- 인사유의자 관리 
	AND		CASE WHEN @인사유의자 = 'F' THEN '1'
			ELSE
					CASE
					WHEN SA.사원코드 is not null
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @인사유의자 = 'F' THEN '1'
			ELSE
					CASE
					WHEN SA.사원코드 is not null
					THEN '1'
					ELSE '0'
					END
			END

   -- 환수유의자 관리 
	AND		CASE WHEN @환수유의자 = 'F' THEN '1'
			ELSE
					CASE
					WHEN M4.사원코드 is not null
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @환수유의자 = 'F' THEN '1'
			ELSE
					CASE
					WHEN M4.사원코드 is not null
					THEN '1'
					ELSE '0'
					END
			END

	-- 월초기준 200만 이상자
	AND		CASE WHEN @월초200 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND  OC.원보험료 >= 2000000) 
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @월초200 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND   OC.원보험료 >= 2000000 ) 
					THEN '1'
					ELSE '0'
					END
			END
 
   -- 월초기준  500만 이상자
	AND		CASE WHEN @월초500 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND  OC.원보험료 >= 5000000) 
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @월초500 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND   OC.원보험료 >= 5000000 ) 
					THEN '1'
					ELSE '0'
					END
			END
	--12. 종신30만↑
	AND		CASE WHEN @종신기준 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
																OC.보종코드 IN ('생종','생보','생변종') AND OC.원보험료 >= 300000
																))
					THEN '1'
					ELSE '1'
					END
			END
		=	CASE WHEN @종신기준 = 'F' THEN '1'
			ELSE
					CASE 
					WHEN	(LEFT(OC.보험사코드, 4) = 'ISR1' AND (
																OC.보종코드 IN ('생종','생보','생변종') AND OC.원보험료 >= 300000
																))
					THEN '1'
					ELSE '0'
					END
			END

    AND OC.모집인사원코드 LIKE @사원코드+'%'

	order by CD.순서3

	/*
  if @환수유의자 ='T' 
	select * from #tmp_결과 a
	   inner join #tmp_환수유의자 b on a.모집인사원코드 = b.사원코드 
	 order by 순서3
  else 
    select * from #tmp_결과 a
	 order by 순서3
	 */