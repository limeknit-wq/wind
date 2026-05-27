

-- =============================================
-- Author:		IC,KIM
-- Create date: 2016.11.01
-- Description:	분급대상 증권 등록 - 조회(분급대상선정을 위한 신계약,환수,부활)

-- P_DistributeTargetSecurity_분할대상건_조회 '0','201609','0000000001', '', '20000601', '20161130'
-- P_DistributeTargetSecurity_분할대상건_조회 '1','201609','0000000001', '', '20000601', '20161130' 
-- =============================================

CREATE PROC [dbo].[P_DistributeTargetSecurity_분할대상건_조회](
	  @조회구분		varchar(10)	= ''
	, @업적년월     varchar(6) = ''
	, @점포코드		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''

	, @계약시작일자	varchar(8)	= ''	-- 계약일자(FROM)
	, @계약종료일자	varchar(8)	= ''	-- 계약일자(TO)
)
AS

BEGIN
	SET NOCOUNT ON;

	if @조회구분 = '0' -- 신계약 조회
	begin
		 
		-- S00(전체),C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)

	          select '0' as 분급대상, 업적년월, A.증권번호, 일련번호 순번, A.점포코드, A.보험사코드, C.NM_CODE 보험사명,
	                  B.본부명, B.지사명,B.지점명,D.모집사원코드 모집인사원코드,D.모집_사원명 모집인사원명,D.모집사용인코드,
					  A.계약일자,A.계약자명,D.상품명,A.납입방법, D.최종납입월도 최종월도, A.납입회차,
					  isnull(A.보험료합계,0) 합계보험료,A.보험료 월납기준보험료,A.환산성적,A.모집유지수수료 모집수당, 0 비월납수당,
					  0 선지급수당, A.성과수수료,0 미임차수수료,A.기타수수료,A.수수료합계, A.비고, 
				      case when isnull(F.CONTACTNO, '') <> '' then 'T' else 'F' end as 지급대상등록여부 
	             FROM Pay_증권번호별수수료 A (NOLOCK)     		        
     		          INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드  
					  left outer join SY_HRCODE  C on A.보험사코드 = C.CD_CODE and C.CL_CODE ='IS01'
					  left outer join 계약마스터v D on A.보험사코드 = D.보험사코드 and A.증권번호 = D.증권번호 
					  -- 분할로 등록된 건만 조회
						left outer join BR_DIVIEDRETURN_TARGET_ROWDATA as F (nolock) on A.보험사코드 = F.ISRCORPCD and A.증권번호 = F.CONTACTNO
                WHERE A.업적년월 = @업적년월
     		      AND A.납입회차 = 1
				  AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
				  and A.보험사코드 like 'ISR1%'
				  AND F.CONTACTNO IS NULL
				  AND A.계약구분정보 in ('C01','C02')    -- C01(신규),C02(유지)
				  -- 생보전체, 손보전체
		          and (case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(A.보험사코드, 4)
																	else A.보험사코드
																	end
																end)
			         =(case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(@보험사코드, 4)
																	else @보험사코드
																	end
															end)
				ORDER BY B.순서3

	end -- end of if @조회구분 = '0'


	if @조회구분 = '1' -- 환수/부활 조회
	begin
	          select '0' as 분급대상, 업적년월, A.증권번호, 일련번호 순번, A.점포코드, A.보험사코드, C.NM_CODE 보험사명,
	                  B.본부명, B.지사명,B.지점명,D.모집사원코드 모집인사원코드,D.모집_사원명 모집인사원명,D.모집사용인코드 FP코드,
					  A.계약일자,A.계약자명,D.상품명,A.납입방법, D.최종납입월도 최종월도, A.납입회차, A.보험료,
					  A.환산성적, A.환수성적, A.부활성적, isnull(A.환수성적,0)+isnull(A.부활성적,0) 환수부활환산,'' 환수사유, A.환수수수료 수당환수, A.비고 ,
					  case when isnull(E.CONTACTNO, '') <> '' then 'T' else 'F' end as 지급대상등록여부,
				      case when isnull(F.CONTACTNO, '') <> '' then 'T' else 'F' end as 환수대상등록여부 
	             FROM Pay_증권번호별수수료 A (NOLOCK)     		        
     		          INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드  
					  left outer join SY_HRCODE  C on A.보험사코드 = C.CD_CODE and C.CL_CODE ='IS01'
					  left outer join 계약마스터v D on A.보험사코드 = D.보험사코드 and A.증권번호 = D.증권번호 
					  -- 분할로 등록된 건만 조회
						inner join BR_DIVIEDPAY_TARGET_ROWDATA as E (nolock)
						on A.보험사코드 = E.ISRCORPCD and A.증권번호 = E.CONTACTNO
						left outer join BR_DIVIEDRETURN_TARGET_ROWDATA as F (nolock) on A.보험사코드 = F.ISRCORPCD and A.증권번호 = F.CONTACTNO
                WHERE A.업적년월 = @업적년월 
     		      --AND A.납입회차 = 1
				  AND A.계약일자 BETWEEN @계약시작일자 AND @계약종료일자
				  and A.보험사코드 like 'ISR1%'
				  AND F.CONTACTNO IS NULL   -- 환수로 이미 잡은건 제외.
				  AND A.계약구분정보 in ('C08')    -- C08(환수),C09(부활)
				  -- 생보전체, 손보전체
		          and (case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(A.보험사코드, 4)
																	else A.보험사코드
																	end
																end)
			         =(case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(@보험사코드, 4)
																	else @보험사코드
																	end
																end)
                   ORDER BY B.순서3 


 
	end -- end of if @조회구분 = '1'
END
