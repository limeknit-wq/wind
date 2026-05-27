






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-12
-- Description: W-Challenge 평가현황 조회

-- 누적달성주차 전체:전체, 12주 : 12주~24주, 25주: 25주~49주, 50주: 50주 이상
-- exec P_Promotion_Wchallenge평가현황_조회 '0000000001','','201905','F','-1',0,'',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge평가현황_조회]
@점포코드				AS VARCHAR(10)
, @도전부문				AS VARCHAR(3) = ''
, @도전년월				AS VARCHAR(6)
, @조회조건포함여부		AS VARCHAR(1)	--T:도전일자 검색포함,F:도전일자 검색미포함(=전체조회)
, @누적달성주차_시작	AS INT			 
, @누적달성주차_종료	AS INT			
, @사원코드				AS VARCHAR(10)
, @사원명				AS VARCHAR(40)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			IF @조회조건포함여부 = 'T'
			BEGIN
				SELECT
					W.최종집계년월 업적년월		,HU.본부			, HU.본부명				, HU.지점			, HU.지점명			
					, W.모집사원코드 사원코드	, HU.사원명			, 도전일자				, W.도전부문		, W.누적성공주차	
					, W3.구분					, W.청약철회반송	, W.유지율2_6응당		, W.유지율2_7확정	, W.유지율2_13확정	
					, W.최종평가				, W.수정사원코드	, W.수정일자
				INTO #Promotion_w_평가현황_임시T
				FROM Promotion_w_평가현황 W
				LEFT OUTER JOIN Promotion_w_예외사항 W3			ON W.모집사원코드	= W3.사원코드
				LEFT OUTER JOIN 사원마스터V HU					ON W.모집사원코드	= HU.사원코드
				LEFT OUTER JOIN F_ORG_TopDown(@점포코드) gr		ON HU.직상점포코드	= gr.점포코드
				WHERE	LEFT(W.도전일자,6) = @도전년월		
				  AND	W.도전부문 LIKE ISNULL(@도전부문,'') + '%'
				  AND	W.모집사원코드 LIKE ISNULL(@사원코드,'') + '%'

				IF @누적달성주차_시작 < 0	--누적달성주차 전체 선택시
				BEGIN
					SELECT 
						업적년월		, HU.본부		, HU.본부명			, HU.지점			, HU.지점명			
						, HU.사원코드	, HU.사원명		, 도전일자			, 도전부문			, 누적성공주차		
						, 구분			, 청약철회반송	, 유지율2_6응당		, 유지율2_7확정		, 유지율2_13확정	
						, 최종평가		, TMP.수정사원코드	, TMP.수정일자
					FROM #Promotion_w_평가현황_임시T TMP
					RIGHT OUTER JOIN 사원마스터V HU ON TMP.사원코드 = HU.사원코드
					LEFT OUTER JOIN SY_HRCODE b1			on HU.재직구분 = b1.cd_code and b1.cl_code = 'HU202' --재직구분(001:위촉,002:해촉...)
					LEFT OUTER JOIN SY_HRCODE b2			on HU.직책코드 = b2.cd_code and b2.cl_code = 'IS10' --직급코드(F01:FP)
					WHERE b2.CD_CODE = 'F01'	--FP 대상
					  AND CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE 도전부문 END 
						  =
						  CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE @도전부문 END 
					  AND HU.사원코드 LIKE ISNULL(@사원코드,'') + '%'
					  AND B1.CD_CODE = '001'	--위촉 대상
					ORDER BY 본부,지점,사원코드
				END

				ELSE IF @누적달성주차_시작 = 12 OR @누적달성주차_시작 = 25	--누적달성주차 12주 또는 25주 선택시
				BEGIN
					SELECT 
						업적년월		, HU.본부		, HU.본부명		, HU.지점			, HU.지점명			
						, HU.사원코드	, HU.사원명		, 도전일자		, 도전부문			, 누적성공주차		
						, 구분			, 청약철회반송	, 유지율2_6응당	, 유지율2_7확정		, 유지율2_13확정	
						, 최종평가		, TMP.수정사원코드	, TMP.수정일자
					FROM #Promotion_w_평가현황_임시T TMP
					RIGHT OUTER JOIN 사원마스터V HU ON TMP.사원코드 = HU.사원코드
					LEFT OUTER JOIN SY_HRCODE b1			on HU.재직구분 = b1.cd_code and b1.cl_code = 'HU202' --재직구분(001:위촉,002:해촉...)
					LEFT OUTER JOIN SY_HRCODE b2			on HU.직책코드 = b2.cd_code and b2.cl_code = 'IS10' --직급코드(F01:FP)
					WHERE b2.CD_CODE = 'F01'	--FP 대상
					  AND 누적성공주차 >= @누적달성주차_시작 
					  AND 누적성공주차 <= @누적달성주차_종료 
					  AND CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE 도전부문 END 
						  =
						  CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE @도전부문 END 
					  AND HU.사원코드 LIKE ISNULL(@사원코드,'') + '%'
					  AND B1.CD_CODE = '001'	--위촉 대상
					ORDER BY 본부,지점,사원코드
				END

				ELSE IF @누적달성주차_시작 = 50	--누적달성주차 50주 선택시
				BEGIN
					SELECT 
						업적년월		, HU.본부		, HU.본부명		, HU.지점			, HU.지점명			
						, HU.사원코드	, HU.사원명		, 도전일자		, 도전부문			, 누적성공주차		
						, 구분			, 청약철회반송	, 유지율2_6응당	, 유지율2_7확정		, 유지율2_13확정	
						, 최종평가		, TMP.수정사원코드	, TMP.수정일자
					FROM #Promotion_w_평가현황_임시T TMP
					RIGHT OUTER JOIN 사원마스터V HU ON TMP.사원코드 = HU.사원코드
					LEFT OUTER JOIN SY_HRCODE b1			on HU.재직구분 = b1.cd_code and b1.cl_code = 'HU202' --재직구분(001:위촉,002:해촉...)
					LEFT OUTER JOIN SY_HRCODE b2			on HU.직책코드 = b2.cd_code and b2.cl_code = 'IS10' --직급코드(F01:FP)
					WHERE b2.CD_CODE = 'F01'	--FP 대상
					  AND 누적성공주차 >= @누적달성주차_시작 
					  AND CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE 도전부문 END 
						  =
						  CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE @도전부문 END 
					  AND HU.사원코드 LIKE ISNULL(@사원코드,'') + '%'
					  AND B1.CD_CODE = '001'	--위촉 대상
					ORDER BY 본부,지점,사원코드
				END
			END
		
			IF @조회조건포함여부 = 'F'
			BEGIN
				SELECT
					W.최종집계년월 업적년월		,HU.본부			, HU.본부명				, HU.지점			, HU.지점명			
					, W.모집사원코드 사원코드	, HU.사원명			, 도전일자				, W.도전부문		, W.누적성공주차	
					, W3.구분					, W.청약철회반송	, W.유지율2_6응당		, W.유지율2_7확정	, W.유지율2_13확정	
					, W.최종평가				, W.수정사원코드	, W.수정일자
				INTO #Promotion_w_평가현황_임시F
				FROM Promotion_w_평가현황 W
				LEFT OUTER JOIN Promotion_w_예외사항 W3			ON W.모집사원코드	= W3.사원코드
				LEFT OUTER JOIN 사원마스터V HU					ON W.모집사원코드	= HU.사원코드
				LEFT OUTER JOIN F_ORG_TopDown(@점포코드) gr		ON HU.직상점포코드	= gr.점포코드
				WHERE	W.도전부문 LIKE ISNULL(@도전부문,'') + '%'
				  AND	W.모집사원코드 LIKE ISNULL(@사원코드,'') + '%'

				IF @누적달성주차_시작 < 0	--누적달성주차 전체 선택시
				BEGIN
					SELECT 
						업적년월		, HU.본부		, HU.본부명			, HU.지점			, HU.지점명			
						, HU.사원코드	, HU.사원명		, 도전일자			, 도전부문			, 누적성공주차		
						, 구분			, 청약철회반송	, 유지율2_6응당		, 유지율2_7확정		, 유지율2_13확정	
						, 최종평가		, TMP.수정사원코드	, TMP.수정일자
					FROM #Promotion_w_평가현황_임시F TMP
					RIGHT OUTER JOIN 사원마스터V HU ON TMP.사원코드 = HU.사원코드
					LEFT OUTER JOIN SY_HRCODE b1			on HU.재직구분 = b1.cd_code and b1.cl_code = 'HU202' --재직구분(001:위촉,002:해촉...)
					LEFT OUTER JOIN SY_HRCODE b2			on HU.직책코드 = b2.cd_code and b2.cl_code = 'IS10' --직급코드(F01:FP)
					WHERE b2.CD_CODE = 'F01'	--FP 대상
					  AND CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE 도전부문 END 
						  =
						  CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE @도전부문 END 
					  AND HU.사원코드 LIKE ISNULL(@사원코드,'') + '%'
					  AND B1.CD_CODE = '001'	--위촉 대상
					ORDER BY 본부,지점,사원코드
				END

				ELSE IF @누적달성주차_시작 = 12 OR @누적달성주차_시작 = 25	--누적달성주차 12주 또는 25주 선택시
				BEGIN
					SELECT 
						업적년월		, HU.본부		, HU.본부명		, HU.지점			, HU.지점명			
						, HU.사원코드	, HU.사원명		, 도전일자		, 도전부문			, 누적성공주차		
						, 구분			, 청약철회반송	, 유지율2_6응당	, 유지율2_7확정		, 유지율2_13확정	
						, 최종평가		, TMP.수정사원코드	, TMP.수정일자
					FROM #Promotion_w_평가현황_임시F TMP
					RIGHT OUTER JOIN 사원마스터V HU ON TMP.사원코드 = HU.사원코드
					LEFT OUTER JOIN SY_HRCODE b1			on HU.재직구분 = b1.cd_code and b1.cl_code = 'HU202' --재직구분(001:위촉,002:해촉...)
					LEFT OUTER JOIN SY_HRCODE b2			on HU.직책코드 = b2.cd_code and b2.cl_code = 'IS10' --직급코드(F01:FP)
					WHERE b2.CD_CODE = 'F01'	--FP 대상
					  AND 누적성공주차 >= @누적달성주차_시작 
					  AND 누적성공주차 <= @누적달성주차_종료 
					  AND CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE 도전부문 END 
						  =
						  CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE @도전부문 END 
					  AND HU.사원코드 LIKE ISNULL(@사원코드,'') + '%'
					  AND B1.CD_CODE = '001'	--위촉 대상
					ORDER BY 본부,지점,사원코드
				END

				ELSE IF @누적달성주차_시작 = 50	--누적달성주차 50주 선택시
				BEGIN
					SELECT 
						업적년월		, HU.본부		, HU.본부명		, HU.지점			, HU.지점명			
						, HU.사원코드	, HU.사원명		, 도전일자		, 도전부문			, 누적성공주차		
						, 구분			, 청약철회반송	, 유지율2_6응당	, 유지율2_7확정		, 유지율2_13확정	
						, 최종평가		, TMP.수정사원코드	, TMP.수정일자
					FROM #Promotion_w_평가현황_임시F TMP
					RIGHT OUTER JOIN 사원마스터V HU ON TMP.사원코드 = HU.사원코드
					LEFT OUTER JOIN SY_HRCODE b1			on HU.재직구분 = b1.cd_code and b1.cl_code = 'HU202' --재직구분(001:위촉,002:해촉...)
					LEFT OUTER JOIN SY_HRCODE b2			on HU.직책코드 = b2.cd_code and b2.cl_code = 'IS10' --직급코드(F01:FP)
					WHERE b2.CD_CODE = 'F01'	--FP 대상
					  AND 누적성공주차 >= @누적달성주차_시작 
					  AND CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE 도전부문 END 
						  =
						  CASE WHEN ISNULL(@도전부문,'') = '' THEN '1' ELSE @도전부문 END 
					  AND HU.사원코드 LIKE ISNULL(@사원코드,'') + '%'
					  AND B1.CD_CODE = '001'	--위촉 대상
					ORDER BY 본부,지점,사원코드
				END
			END
			
			
		END
	
    --W-Challenge 평가현황 조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


