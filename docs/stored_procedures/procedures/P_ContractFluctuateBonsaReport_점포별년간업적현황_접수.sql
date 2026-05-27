-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.08
-- Description:	점포별 년간 업적 현황(본사) 

-- EXEC P_ContractFluctuateBonsaReport_점포별년간업적현황_접수 '0000000001','2016'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractFluctuateBonsaReport_점포별년간업적현황_접수]
@점포코드		AS NVARCHAR(10)
, @업적년도		AS NVARCHAR(4)

AS
BEGIN
	
	SET NOCOUNT ON;

	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	CREATE TABLE #TEMP_최종결과(
	 	점포코드					NVARCHAR(10)
	,   본부						NVARCHAR(10)
	,	본부명						NVARCHAR(100)
	,	지사						NVARCHAR(10)
	,	지사명						NVARCHAR(100)
	,	지점						NVARCHAR(10)
	,	지점명						NVARCHAR(100)
	,   순서						BIGINT
	--,   순서2						BIGINT
	,	레벨						INT 
  
	--1월 재적/위촉/유실적/월납P/수수료/유지율
	,	M01_재적					INT
	,	M01_위촉					INT
	,	M01_유실적					INT
	,	M01_월납P					NUMERIC(18,0)
	,	M01_수수료					NUMERIC(18,0)
	,	M01_유지율					NUMERIC(18,2)
	--2월 재적/위촉/유실적/월납P/수수료/유지율
	,	M02_재적					INT
	,	M02_위촉					INT
	,	M02_유실적					INT
	,	M02_월납P					NUMERIC(18,0)
	,	M02_수수료					NUMERIC(18,0)
	,	M02_유지율					NUMERIC(18,2)
	--3월 재적/위촉/유실적/월납P/수수료/유지율
	,	M03_재적					INT
	,	M03_위촉					INT
	,	M03_유실적					INT
	,	M03_월납P					NUMERIC(18,0)
	,	M03_수수료					NUMERIC(18,0)
	,	M03_유지율					NUMERIC(18,2)
	--4월 재적/위촉/유실적/월납P/수수료/유지율
	,	M04_재적					INT
	,	M04_위촉					INT
	,	M04_유실적					INT
	,	M04_월납P					NUMERIC(18,0)
	,	M04_수수료					NUMERIC(18,0)
	,	M04_유지율					NUMERIC(18,2)
	--5월 재적/위촉/유실적/월납P/수수료/유지율
	,	M05_재적					INT
	,	M05_위촉					INT
	,	M05_유실적					INT
	,	M05_월납P					NUMERIC(18,0)
	,	M05_수수료					NUMERIC(18,0)
	,	M05_유지율					NUMERIC(18,2)
	--6월 재적/위촉/유실적/월납P/수수료/유지율
	,	M06_재적					INT
	,	M06_위촉					INT
	,	M06_유실적					INT
	,	M06_월납P					NUMERIC(18,0)
	,	M06_수수료					NUMERIC(18,0)
	,	M06_유지율					NUMERIC(18,2)
	--7월 재적/위촉/유실적/월납P/수수료/유지율
	,	M07_재적					INT
	,	M07_위촉					INT
	,	M07_유실적					INT
	,	M07_월납P					NUMERIC(18,0)
	,	M07_수수료					NUMERIC(18,0)
	,	M07_유지율					NUMERIC(18,2)
	--8월 재적/위촉/유실적/월납P/수수료/유지율
	,	M08_재적					INT
	,	M08_위촉					INT
	,	M08_유실적					INT
	,	M08_월납P					NUMERIC(18,0)
	,	M08_수수료					NUMERIC(18,0)
	,	M08_유지율					NUMERIC(18,2)
	--9월 재적/위촉/유실적/월납P/수수료/유지율
	,	M09_재적					INT
	,	M09_위촉					INT
	,	M09_유실적					INT
	,	M09_월납P					NUMERIC(18,0)
	,	M09_수수료					NUMERIC(18,0)
	,	M09_유지율					NUMERIC(18,2)
	--10월 재적/위촉/유실적/월납P/수수료/유지율
	,	M10_재적					INT
	,	M10_위촉					INT
	,	M10_유실적					INT
	,	M10_월납P					NUMERIC(18,0)
	,	M10_수수료					NUMERIC(18,0)
	,	M10_유지율					NUMERIC(18,2)
	--11월 재적/위촉/유실적/월납P/수수료/유지율
	,	M11_재적					INT
	,	M11_위촉					INT
	,	M11_유실적					INT
	,	M11_월납P					NUMERIC(18,0)
	,	M11_수수료					NUMERIC(18,0)
	,	M11_유지율					NUMERIC(18,2)
	--12월 재적/위촉/유실적/월납P/수수료/유지율
	,	M12_재적					INT
	,	M12_위촉					INT
	,	M12_유실적					INT
	,	M12_월납P					NUMERIC(18,0)
	,	M12_수수료					NUMERIC(18,0)
	,	M12_유지율					NUMERIC(18,2)
	)

	/************************************************************************************************************************************************************************************
	  1.기본자료집계
	*************************************************************************************************************************************************************************************/
	SELECT	BR.본부				 
	,		BR.단축본부명		AS 본부명
	,		BR.지사				 
	,		BR.지사명			 
	,		BR.지점				 
	,		BR.지점명			 
	 
	,		BR.순서3			AS 순서1
	--,		DV.순서3			AS 순서2	
	,		0					AS 레벨
 
	--1월 재적/위촉/유실적/월납P/수수료/유지율
	,		M01_재적		=	ISNULL(SUM(CT.JCOUNT_M01), 0)
	,		M01_위촉		=	ISNULL(SUM(CT.WCOUNT_M01), 0)
	,		M01_유실적		=	ISNULL(SUM(CT.UCOUNT_M01), 0)
	,		M01_월납P		=	ISNULL(SUM(CT.MNAPP_M01), 0)
	,		M01_수수료		=	ISNULL(SUM(CT.PREM_M01), 0)
	,		M01_유지		=	ISNULL(SUM(CT.YUJI_M01),0)		 	
	,		M01_모집		=	ISNULL(SUM(CT.MOJI_M01),0)		 

	/*,		M01_유지율		=	CASE WHEN SUM(CT.YUJI_M01) > SUM(CT.MOJI_M01)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M01), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M01) / SUM(CT.MOJI_M01)) * 100, 4)
										END
								END*/
	--2월 재적/위촉/유실적/월납P/수수료/유지율
	,		M02_재적		=	ISNULL(SUM(CT.JCOUNT_M02), 0)
	,		M02_위촉		=	ISNULL(SUM(CT.WCOUNT_M02), 0)
	,		M02_유실적		=	ISNULL(SUM(CT.UCOUNT_M02), 0)
	,		M02_월납P		=	ISNULL(SUM(CT.MNAPP_M02), 0)
	,		M02_수수료		=	ISNULL(SUM(CT.PREM_M02), 0)
	,		M02_유지		=	ISNULL(SUM(CT.YUJI_M02), 0)		 	
	,		M02_모집		=	ISNULL(SUM(CT.MOJI_M02), 0)	

	/*,		M02_유지율		=	CASE WHEN SUM(CT.YUJI_M02) > SUM(CT.MOJI_M02)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M02), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M02) / SUM(CT.MOJI_M02)) * 100, 4)
										END
								END*/
	--3월 재적/위촉/유실적/월납P/수수료/유지율
	,		M03_재적		=	ISNULL(SUM(CT.JCOUNT_M03), 0)
	,		M03_위촉		=	ISNULL(SUM(CT.WCOUNT_M03), 0)
	,		M03_유실적		=	ISNULL(SUM(CT.UCOUNT_M03), 0)
	,		M03_월납P		=	ISNULL(SUM(CT.MNAPP_M03), 0)
	,		M03_수수료		=	ISNULL(SUM(CT.PREM_M03), 0)
	,		M03_유지		=	ISNULL(SUM(CT.YUJI_M03), 0)		 	
	,		M03_모집		=	ISNULL(SUM(CT.MOJI_M03), 0)	

	/*,		M03_유지율		=	CASE WHEN SUM(CT.YUJI_M03) > SUM(CT.MOJI_M03)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M03), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M03) / SUM(CT.MOJI_M03)) * 100, 4)
										END
								END*/
	--4월 재적/위촉/유실적/월납P/수수료/유지율
	,		M04_재적		=	ISNULL(SUM(CT.JCOUNT_M04), 0)
	,		M04_위촉		=	ISNULL(SUM(CT.WCOUNT_M04), 0)
	,		M04_유실적		=	ISNULL(SUM(CT.UCOUNT_M04), 0)
	,		M04_월납P		=	ISNULL(SUM(CT.MNAPP_M04), 0)
	,		M04_수수료		=	ISNULL(SUM(CT.PREM_M04), 0)
	,		M04_유지		=	ISNULL(SUM(CT.YUJI_M04), 0)		 	
	,		M04_모집		=	ISNULL(SUM(CT.MOJI_M04), 0)	
	/*,		M04_유지율		=	CASE WHEN SUM(CT.YUJI_M04) > SUM(CT.MOJI_M04)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M04), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M04) / SUM(CT.MOJI_M04)) * 100, 4)
										END
								END*/
	--5월 재적/위촉/유실적/월납P/수수료/유지율
	,		M05_재적		=	ISNULL(SUM(CT.JCOUNT_M05), 0)
	,		M05_위촉		=	ISNULL(SUM(CT.WCOUNT_M05), 0)
	,		M05_유실적		=	ISNULL(SUM(CT.UCOUNT_M05), 0)
	,		M05_월납P		=	ISNULL(SUM(CT.MNAPP_M05), 0)
	,		M05_수수료		=	ISNULL(SUM(CT.PREM_M05), 0)
	,		M05_유지		=	ISNULL(SUM(CT.YUJI_M05), 0)		 	
	,		M05_모집		=	ISNULL(SUM(CT.MOJI_M05), 0)	

	/*,		M05_유지율		=	CASE WHEN SUM(CT.YUJI_M05) > SUM(CT.MOJI_M05)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M05), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M05) / SUM(CT.MOJI_M05)) * 100, 4)
										END
								END*/
	--6월 재적/위촉/유실적/월납P/수수료/유지율
	,		M06_재적		=	ISNULL(SUM(CT.JCOUNT_M06), 0)
	,		M06_위촉		=	ISNULL(SUM(CT.WCOUNT_M06), 0)
	,		M06_유실적		=	ISNULL(SUM(CT.UCOUNT_M06), 0)
	,		M06_월납P		=	ISNULL(SUM(CT.MNAPP_M06), 0)
	,		M06_수수료		=	ISNULL(SUM(CT.PREM_M06), 0)
	,		M06_유지		=	ISNULL(SUM(CT.YUJI_M06), 0)		 	
	,		M06_모집		=	ISNULL(SUM(CT.MOJI_M06), 0)	
	/*,		M06_유지율		=	CASE WHEN SUM(CT.YUJI_M06) > SUM(CT.MOJI_M06)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M06), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M06) / SUM(CT.MOJI_M06)) * 100, 4)
										END
								END*/
	--7월 재적/위촉/유실적/월납P/수수료/유지율
	,		M07_재적		=	ISNULL(SUM(CT.JCOUNT_M07), 0)
	,		M07_위촉		=	ISNULL(SUM(CT.WCOUNT_M07), 0)
	,		M07_유실적		=	ISNULL(SUM(CT.UCOUNT_M07), 0)
	,		M07_월납P		=	ISNULL(SUM(CT.MNAPP_M07), 0)
	,		M07_수수료		=	ISNULL(SUM(CT.PREM_M07), 0)
	,		M07_유지		=	ISNULL(SUM(CT.YUJI_M07), 0)		 	
	,		M07_모집		=	ISNULL(SUM(CT.MOJI_M07), 0)	
	/*,		M07_유지율		=	CASE WHEN SUM(CT.YUJI_M07) > SUM(CT.MOJI_M07)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M07), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M07) / SUM(CT.MOJI_M07)) * 100, 4)
										END
								END*/
	--8월 재적/위촉/유실적/월납P/수수료/유지율
	,		M08_재적		=	ISNULL(SUM(CT.JCOUNT_M08), 0)
	,		M08_위촉		=	ISNULL(SUM(CT.WCOUNT_M08), 0)
	,		M08_유실적		=	ISNULL(SUM(CT.UCOUNT_M08), 0)
	,		M08_월납P		=	ISNULL(SUM(CT.MNAPP_M08), 0)
	,		M08_수수료		=	ISNULL(SUM(CT.PREM_M08), 0)
	,		M08_유지		=	ISNULL(SUM(CT.YUJI_M08), 0)		 	
	,		M08_모집		=	ISNULL(SUM(CT.MOJI_M08), 0)	

	/*,		M08_유지율		=	CASE WHEN SUM(CT.YUJI_M08) > SUM(CT.MOJI_M08)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M08), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M08) / SUM(CT.MOJI_M08)) * 100, 4)
										END
								END*/
	--9월 재적/위촉/유실적/월납P/수수료/유지율
	,		M09_재적		=	ISNULL(SUM(CT.JCOUNT_M09), 0)
	,		M09_위촉		=	ISNULL(SUM(CT.WCOUNT_M09), 0)
	,		M09_유실적		=	ISNULL(SUM(CT.UCOUNT_M09), 0)
	,		M09_월납P		=	ISNULL(SUM(CT.MNAPP_M09), 0)
	,		M09_수수료		=	ISNULL(SUM(CT.PREM_M09), 0)
	,		M09_유지		=	ISNULL(SUM(CT.YUJI_M09), 0)		 	
	,		M09_모집		=	ISNULL(SUM(CT.MOJI_M09), 0)	

	/*,		M09_유지율		=	CASE WHEN SUM(CT.YUJI_M09) > SUM(CT.MOJI_M09)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M09), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M09) / SUM(CT.MOJI_M09)) * 100, 4)
										END
								END*/
	--10월 재적/위촉/유실적/월납P/수수료/유지율
	,		M10_재적		=	ISNULL(SUM(CT.JCOUNT_M10), 0)
	,		M10_위촉		=	ISNULL(SUM(CT.WCOUNT_M10), 0)
	,		M10_유실적		=	ISNULL(SUM(CT.UCOUNT_M10), 0)
	,		M10_월납P		=	ISNULL(SUM(CT.MNAPP_M10), 0)
	,		M10_수수료		=	ISNULL(SUM(CT.PREM_M10), 0)
	,		M10_유지		=	ISNULL(SUM(CT.YUJI_M10), 0)		 	
	,		M10_모집		=	ISNULL(SUM(CT.MOJI_M10), 0)	

	/*,		M10_유지율		=	CASE WHEN SUM(CT.YUJI_M10) > SUM(CT.MOJI_M10)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M10), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M10) / SUM(CT.MOJI_M10)) * 100, 4)
										END
								END*/
	--11월 재적/위촉/유실적/월납P/수수료/유지율
	,		M11_재적		=	ISNULL(SUM(CT.JCOUNT_M11), 0)
	,		M11_위촉		=	ISNULL(SUM(CT.WCOUNT_M11), 0)
	,		M11_유실적		=	ISNULL(SUM(CT.UCOUNT_M11), 0)
	,		M11_월납P		=	ISNULL(SUM(CT.MNAPP_M11), 0)
	,		M11_수수료		=	ISNULL(SUM(CT.PREM_M11), 0)
	,		M11_유지		=	ISNULL(SUM(CT.YUJI_M11), 0)		 	
	,		M11_모집		=	ISNULL(SUM(CT.MOJI_M11), 0)	

	/*,		M11_유지율		=	CASE WHEN SUM(CT.YUJI_M11) > SUM(CT.MOJI_M11)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M11), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M11) / SUM(CT.MOJI_M11)) * 100, 4)
										END
								END*/
	--12월 재적/위촉/유실적/월납P/수수료/유지율
	,		M12_재적		=	ISNULL(SUM(CT.JCOUNT_M12), 0)
	,		M12_위촉		=	ISNULL(SUM(CT.WCOUNT_M12), 0)
	,		M12_유실적		=	ISNULL(SUM(CT.UCOUNT_M12), 0)
	,		M12_월납P		=	ISNULL(SUM(CT.MNAPP_M12), 0)
	,		M12_수수료		=	ISNULL(SUM(CT.PREM_M12), 0)
	,		M12_유지		=	ISNULL(SUM(CT.YUJI_M12), 0)		 	
	,		M12_모집		=	ISNULL(SUM(CT.MOJI_M12), 0)	

	/*,		M12_유지율		=	CASE WHEN SUM(CT.YUJI_M12) > SUM(CT.MOJI_M12)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(CT.MOJI_M12), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(CT.YUJI_M12) / SUM(CT.MOJI_M12)) * 100, 4)
										END
								END*/
	 
	INTO	#TEMP_기본자료
	FROM	BR_BRANCH_YEAR_NOTACCOUNT				CT
			LEFT OUTER JOIN 점포마스터V				BR	ON	CT.CD_BRANCH = BR.점포코드
		--	LEFT OUTER JOIN 점포마스터V				DV	ON	CT.CD_DIVISION = DV.점포코드
		--	LEFT OUTER JOIN 점포마스터V				RG	ON	CT.CD_REGION = RG.점포코드
			LEFT OUTER JOIN (
							--점포 건제순
							SELECT	AC.점포코드			AS CD_DEPT
							 
							FROM	점포마스터				AC
 
							WHERE	  
							--AND		BR.YN_VIEW = 'T'
							--AND		AC.YN_USE = 'T'
							--영업중인 점포만 보이게 2012.11.14	박종규 차장님
							 		AC.점포영업유무 = 'T'
							AND		AC.점포코드 NOT IN ('0000000001','0000000010','0000000271','0000000896','0000000897','0000000915','0000000916','0000000920')
							AND		AC.점포코드 IS NOT NULL
							 
							)						SS	ON	BR.점포코드 = SS.CD_DEPT
	WHERE	CT.ACCYYYY = @업적년도
	--AND		LEFT(CT.CD_BRANCH, 4) NOT IN ('A000','A001','A002','A003','A901','A902','A903')
	GROUP BY BR.본부, BR.단축본부명, BR.지사, BR.지사명, BR.지점, BR.지점명, BR.순서3	

	/************************************************************************************************************************************************************************************
	  2.회사계
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TEMP_최종결과
	SELECT  '0000000001'	AS 점포코드
	,		'0000000001'	AS 본부
	,		'회사계'		AS 본부명
	,		''				AS 지사
	,		''				AS 지사명
	,		''				AS 지점
	,		''				AS 지점명
	,		0				AS 순서
	,		0				AS 레벨
	 
  
	,		SUM(ISNULL(M01_재적,0))
	,		SUM(ISNULL(M01_위촉,0))
	,		SUM(ISNULL(M01_유실적,0))
	,		SUM(ISNULL(M01_월납P,0))
	,		SUM(ISNULL(M01_수수료,0))
	--,		SUM(ISNULL(M01_유지율,0)) 
	,		CASE WHEN SUM(M01_유지) > SUM(M01_모집) THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M01_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M01_유지) / SUM(M01_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M02_재적,0))
	,		SUM(ISNULL(M02_위촉,0))
	,		SUM(ISNULL(M02_유실적,0))
	,		SUM(ISNULL(M02_월납P,0))
	,		SUM(ISNULL(M02_수수료,0))
	--,		SUM(ISNULL(M02_유지율,0)) 
	,		CASE WHEN SUM(M02_유지) > SUM(M02_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M02_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M02_유지) / SUM(M02_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M03_재적,0))
	,		SUM(ISNULL(M03_위촉,0))
	,		SUM(ISNULL(M03_유실적,0))
	,		SUM(ISNULL(M03_월납P,0))
	,		SUM(ISNULL(M03_수수료,0))
	--,		SUM(ISNULL(M03_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M03_유지) > SUM(M03_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M03_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M03_유지) / SUM(M03_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M04_재적,0))
	,		SUM(ISNULL(M04_위촉,0))
	,		SUM(ISNULL(M04_유실적,0))
	,		SUM(ISNULL(M04_월납P,0))
	,		SUM(ISNULL(M04_수수료,0))
	--,		SUM(ISNULL(M04_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M04_유지) > SUM(M04_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M04_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M04_유지) / SUM(M04_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M05_재적,0))
	,		SUM(ISNULL(M05_위촉,0))
	,		SUM(ISNULL(M05_유실적,0))
	,		SUM(ISNULL(M05_월납P,0))
	,		SUM(ISNULL(M05_수수료,0))
	--,		SUM(ISNULL(M05_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M05_유지) > SUM(M05_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M05_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M05_유지) / SUM(M05_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M06_재적,0))
	,		SUM(ISNULL(M06_위촉,0))
	,		SUM(ISNULL(M06_유실적,0))
	,		SUM(ISNULL(M06_월납P,0))
	,		SUM(ISNULL(M06_수수료,0))
	--,		SUM(ISNULL(M06_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M06_유지) > SUM(M06_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M06_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M06_유지) / SUM(M06_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M07_재적,0))
	,		SUM(ISNULL(M07_위촉,0))
	,		SUM(ISNULL(M07_유실적,0))
	,		SUM(ISNULL(M07_월납P,0))
	,		SUM(ISNULL(M07_수수료,0))
	--,		SUM(ISNULL(M07_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M07_유지) > SUM(M07_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M07_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M07_유지) / SUM(M07_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M08_재적,0))
	,		SUM(ISNULL(M08_위촉,0))
	,		SUM(ISNULL(M08_유실적,0))
	,		SUM(ISNULL(M08_월납P,0))
	,		SUM(ISNULL(M08_수수료,0))
	--,		SUM(ISNULL(M08_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M08_유지) > SUM(M08_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M08_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M08_유지) / SUM(M08_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M09_재적,0))
	,		SUM(ISNULL(M09_위촉,0))
	,		SUM(ISNULL(M09_유실적,0))
	,		SUM(ISNULL(M09_월납P,0))
	,		SUM(ISNULL(M09_수수료,0))
	--,		SUM(ISNULL(M09_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M09_유지) > SUM(M09_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M09_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M09_유지) / SUM(M09_모집)) * 100, 4)
										END
								END
	
	,		SUM(ISNULL(M10_재적,0))
	,		SUM(ISNULL(M10_위촉,0))
	,		SUM(ISNULL(M10_유실적,0))
	,		SUM(ISNULL(M10_월납P,0))
	,		SUM(ISNULL(M10_수수료,0))
	--,		SUM(ISNULL(M10_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M10_유지) > SUM(M10_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M10_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M10_유지) / SUM(M10_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M11_재적,0))
	,		SUM(ISNULL(M11_위촉,0))
	,		SUM(ISNULL(M11_유실적,0))
	,		SUM(ISNULL(M11_월납P,0))
	,		SUM(ISNULL(M11_수수료,0))
	--,		SUM(ISNULL(M11_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M11_유지) > SUM(M11_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M11_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M11_유지) / SUM(M11_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M12_재적,0))
	,		SUM(ISNULL(M12_위촉,0))
	,		SUM(ISNULL(M12_유실적,0))
	,		SUM(ISNULL(M12_월납P,0))
	,		SUM(ISNULL(M12_수수료,0))
	--,		SUM(ISNULL(M12_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M12_유지) > SUM(M12_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M12_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M12_유지) / SUM(M12_모집)) * 100, 4)
										END
								END
	
	
	
	FROM #TEMP_기본자료

	/************************************************************************************************************************************************************************************
	  3.본부계
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TEMP_최종결과
	SELECT  본부			AS 점포코드
	,		본부			AS 본부
	,		본부명			AS 본부명
	,		''				AS 지사
	,		''				AS 지사명
	,		''				AS 지점
	,		''				AS 지점명
	,		1				AS 순서
	,		1				AS 레벨
	 
  
	,		SUM(ISNULL(M01_재적,0))
	,		SUM(ISNULL(M01_위촉,0))
	,		SUM(ISNULL(M01_유실적,0))
	,		SUM(ISNULL(M01_월납P,0))
	,		SUM(ISNULL(M01_수수료,0))
	--,		SUM(ISNULL(M01_유지율,0)) 
	,		CASE WHEN SUM(M01_유지) > SUM(M01_모집) THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M01_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M01_유지) / SUM(M01_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M02_재적,0))
	,		SUM(ISNULL(M02_위촉,0))
	,		SUM(ISNULL(M02_유실적,0))
	,		SUM(ISNULL(M02_월납P,0))
	,		SUM(ISNULL(M02_수수료,0))
	--,		SUM(ISNULL(M02_유지율,0)) 
	,		CASE WHEN SUM(M02_유지) > SUM(M02_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M02_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M02_유지) / SUM(M02_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M03_재적,0))
	,		SUM(ISNULL(M03_위촉,0))
	,		SUM(ISNULL(M03_유실적,0))
	,		SUM(ISNULL(M03_월납P,0))
	,		SUM(ISNULL(M03_수수료,0))
	--,		SUM(ISNULL(M03_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M03_유지) > SUM(M03_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M03_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M03_유지) / SUM(M03_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M04_재적,0))
	,		SUM(ISNULL(M04_위촉,0))
	,		SUM(ISNULL(M04_유실적,0))
	,		SUM(ISNULL(M04_월납P,0))
	,		SUM(ISNULL(M04_수수료,0))
	--,		SUM(ISNULL(M04_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M04_유지) > SUM(M04_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M04_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M04_유지) / SUM(M04_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M05_재적,0))
	,		SUM(ISNULL(M05_위촉,0))
	,		SUM(ISNULL(M05_유실적,0))
	,		SUM(ISNULL(M05_월납P,0))
	,		SUM(ISNULL(M05_수수료,0))
	--,		SUM(ISNULL(M05_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M05_유지) > SUM(M05_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M05_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M05_유지) / SUM(M05_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M06_재적,0))
	,		SUM(ISNULL(M06_위촉,0))
	,		SUM(ISNULL(M06_유실적,0))
	,		SUM(ISNULL(M06_월납P,0))
	,		SUM(ISNULL(M06_수수료,0))
	--,		SUM(ISNULL(M06_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M06_유지) > SUM(M06_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M06_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M06_유지) / SUM(M06_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M07_재적,0))
	,		SUM(ISNULL(M07_위촉,0))
	,		SUM(ISNULL(M07_유실적,0))
	,		SUM(ISNULL(M07_월납P,0))
	,		SUM(ISNULL(M07_수수료,0))
	--,		SUM(ISNULL(M07_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M07_유지) > SUM(M07_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M07_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M07_유지) / SUM(M07_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M08_재적,0))
	,		SUM(ISNULL(M08_위촉,0))
	,		SUM(ISNULL(M08_유실적,0))
	,		SUM(ISNULL(M08_월납P,0))
	,		SUM(ISNULL(M08_수수료,0))
	--,		SUM(ISNULL(M08_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M08_유지) > SUM(M08_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M08_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M08_유지) / SUM(M08_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M09_재적,0))
	,		SUM(ISNULL(M09_위촉,0))
	,		SUM(ISNULL(M09_유실적,0))
	,		SUM(ISNULL(M09_월납P,0))
	,		SUM(ISNULL(M09_수수료,0))
	--,		SUM(ISNULL(M09_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M09_유지) > SUM(M09_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M09_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M09_유지) / SUM(M09_모집)) * 100, 4)
										END
								END
	
	,		SUM(ISNULL(M10_재적,0))
	,		SUM(ISNULL(M10_위촉,0))
	,		SUM(ISNULL(M10_유실적,0))
	,		SUM(ISNULL(M10_월납P,0))
	,		SUM(ISNULL(M10_수수료,0))
	--,		SUM(ISNULL(M10_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M10_유지) > SUM(M10_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M10_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M10_유지) / SUM(M10_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M11_재적,0))
	,		SUM(ISNULL(M11_위촉,0))
	,		SUM(ISNULL(M11_유실적,0))
	,		SUM(ISNULL(M11_월납P,0))
	,		SUM(ISNULL(M11_수수료,0))
	--,		SUM(ISNULL(M11_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M11_유지) > SUM(M11_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M11_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M11_유지) / SUM(M11_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M12_재적,0))
	,		SUM(ISNULL(M12_위촉,0))
	,		SUM(ISNULL(M12_유실적,0))
	,		SUM(ISNULL(M12_월납P,0))
	,		SUM(ISNULL(M12_수수료,0))
	--,		SUM(ISNULL(M12_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M12_유지) > SUM(M12_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M12_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M12_유지) / SUM(M12_모집)) * 100, 4)
										END
								END
	
	
	
	FROM #TEMP_기본자료

	WHERE 본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY 본부, 본부명
 
	-- 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.본부 = B.점포코드 
	AND		A.순서 = 1
	
	/************************************************************************************************************************************************************************************
	  4.지사계
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TEMP_최종결과
	SELECT  지사			AS 점포코드
	,		본부			AS 본부
	,		본부명			AS 본부명
	,		지사			AS 지사
	,		지사명			AS 지사명
	,		''				AS 지점
	,		''				AS 지점명
	,		1				AS 순서
	,		2				AS 레벨
	 
  
	,		SUM(ISNULL(M01_재적,0))
	,		SUM(ISNULL(M01_위촉,0))
	,		SUM(ISNULL(M01_유실적,0))
	,		SUM(ISNULL(M01_월납P,0))
	,		SUM(ISNULL(M01_수수료,0))
	--,		SUM(ISNULL(M01_유지율,0)) 
	,		CASE WHEN SUM(M01_유지) > SUM(M01_모집) THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M01_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M01_유지) / SUM(M01_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M02_재적,0))
	,		SUM(ISNULL(M02_위촉,0))
	,		SUM(ISNULL(M02_유실적,0))
	,		SUM(ISNULL(M02_월납P,0))
	,		SUM(ISNULL(M02_수수료,0))
	--,		SUM(ISNULL(M02_유지율,0)) 
	,		CASE WHEN SUM(M02_유지) > SUM(M02_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M02_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M02_유지) / SUM(M02_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M03_재적,0))
	,		SUM(ISNULL(M03_위촉,0))
	,		SUM(ISNULL(M03_유실적,0))
	,		SUM(ISNULL(M03_월납P,0))
	,		SUM(ISNULL(M03_수수료,0))
	--,		SUM(ISNULL(M03_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M03_유지) > SUM(M03_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M03_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M03_유지) / SUM(M03_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M04_재적,0))
	,		SUM(ISNULL(M04_위촉,0))
	,		SUM(ISNULL(M04_유실적,0))
	,		SUM(ISNULL(M04_월납P,0))
	,		SUM(ISNULL(M04_수수료,0))
	--,		SUM(ISNULL(M04_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M04_유지) > SUM(M04_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M04_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M04_유지) / SUM(M04_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M05_재적,0))
	,		SUM(ISNULL(M05_위촉,0))
	,		SUM(ISNULL(M05_유실적,0))
	,		SUM(ISNULL(M05_월납P,0))
	,		SUM(ISNULL(M05_수수료,0))
	--,		SUM(ISNULL(M05_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M05_유지) > SUM(M05_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M05_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M05_유지) / SUM(M05_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M06_재적,0))
	,		SUM(ISNULL(M06_위촉,0))
	,		SUM(ISNULL(M06_유실적,0))
	,		SUM(ISNULL(M06_월납P,0))
	,		SUM(ISNULL(M06_수수료,0))
	--,		SUM(ISNULL(M06_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M06_유지) > SUM(M06_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M06_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M06_유지) / SUM(M06_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M07_재적,0))
	,		SUM(ISNULL(M07_위촉,0))
	,		SUM(ISNULL(M07_유실적,0))
	,		SUM(ISNULL(M07_월납P,0))
	,		SUM(ISNULL(M07_수수료,0))
	--,		SUM(ISNULL(M07_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M07_유지) > SUM(M07_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M07_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M07_유지) / SUM(M07_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M08_재적,0))
	,		SUM(ISNULL(M08_위촉,0))
	,		SUM(ISNULL(M08_유실적,0))
	,		SUM(ISNULL(M08_월납P,0))
	,		SUM(ISNULL(M08_수수료,0))
	--,		SUM(ISNULL(M08_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M08_유지) > SUM(M08_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M08_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M08_유지) / SUM(M08_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M09_재적,0))
	,		SUM(ISNULL(M09_위촉,0))
	,		SUM(ISNULL(M09_유실적,0))
	,		SUM(ISNULL(M09_월납P,0))
	,		SUM(ISNULL(M09_수수료,0))
	--,		SUM(ISNULL(M09_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M09_유지) > SUM(M09_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M09_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M09_유지) / SUM(M09_모집)) * 100, 4)
										END
								END
	
	,		SUM(ISNULL(M10_재적,0))
	,		SUM(ISNULL(M10_위촉,0))
	,		SUM(ISNULL(M10_유실적,0))
	,		SUM(ISNULL(M10_월납P,0))
	,		SUM(ISNULL(M10_수수료,0))
	--,		SUM(ISNULL(M10_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M10_유지) > SUM(M10_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M10_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M10_유지) / SUM(M10_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M11_재적,0))
	,		SUM(ISNULL(M11_위촉,0))
	,		SUM(ISNULL(M11_유실적,0))
	,		SUM(ISNULL(M11_월납P,0))
	,		SUM(ISNULL(M11_수수료,0))
	--,		SUM(ISNULL(M11_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M11_유지) > SUM(M11_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M11_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M11_유지) / SUM(M11_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M12_재적,0))
	,		SUM(ISNULL(M12_위촉,0))
	,		SUM(ISNULL(M12_유실적,0))
	,		SUM(ISNULL(M12_월납P,0))
	,		SUM(ISNULL(M12_수수료,0))
	--,		SUM(ISNULL(M12_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M12_유지) > SUM(M12_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M12_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M12_유지) / SUM(M12_모집)) * 100, 4)
										END
								END
	
	
	
	FROM	#TEMP_기본자료

	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY 본부, 본부명, 지사, 지사명
 
	-- 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지사 = B.점포코드 
	AND		A.순서 = 1

	/************************************************************************************************************************************************************************************
	  5.지점계
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TEMP_최종결과
	SELECT  A.지사			AS 점포코드
	,		A.본부			AS 본부
	,		A.본부명		AS 본부명
	,		A.지사			AS 지사
	,		A.지사명		AS 지사명
	,		A.지점			AS 지점
	,		A.지점명		AS 지점명
	,		1				AS 순서
	,		3				AS 레벨
	 
  
	,		SUM(ISNULL(M01_재적,0))
	,		SUM(ISNULL(M01_위촉,0))
	,		SUM(ISNULL(M01_유실적,0))
	,		SUM(ISNULL(M01_월납P,0))
	,		SUM(ISNULL(M01_수수료,0))
	--,		SUM(ISNULL(M01_유지율,0)) 
	,		CASE WHEN SUM(M01_유지) > SUM(M01_모집) THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M01_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M01_유지) / SUM(M01_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M02_재적,0))
	,		SUM(ISNULL(M02_위촉,0))
	,		SUM(ISNULL(M02_유실적,0))
	,		SUM(ISNULL(M02_월납P,0))
	,		SUM(ISNULL(M02_수수료,0))
	--,		SUM(ISNULL(M02_유지율,0)) 
	,		CASE WHEN SUM(M02_유지) > SUM(M02_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M02_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M02_유지) / SUM(M02_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M03_재적,0))
	,		SUM(ISNULL(M03_위촉,0))
	,		SUM(ISNULL(M03_유실적,0))
	,		SUM(ISNULL(M03_월납P,0))
	,		SUM(ISNULL(M03_수수료,0))
	--,		SUM(ISNULL(M03_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M03_유지) > SUM(M03_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M03_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M03_유지) / SUM(M03_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M04_재적,0))
	,		SUM(ISNULL(M04_위촉,0))
	,		SUM(ISNULL(M04_유실적,0))
	,		SUM(ISNULL(M04_월납P,0))
	,		SUM(ISNULL(M04_수수료,0))
	--,		SUM(ISNULL(M04_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M04_유지) > SUM(M04_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M04_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M04_유지) / SUM(M04_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M05_재적,0))
	,		SUM(ISNULL(M05_위촉,0))
	,		SUM(ISNULL(M05_유실적,0))
	,		SUM(ISNULL(M05_월납P,0))
	,		SUM(ISNULL(M05_수수료,0))
	--,		SUM(ISNULL(M05_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M05_유지) > SUM(M05_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M05_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M05_유지) / SUM(M05_모집)) * 100, 4)
										END
								END

	
	,		SUM(ISNULL(M06_재적,0))
	,		SUM(ISNULL(M06_위촉,0))
	,		SUM(ISNULL(M06_유실적,0))
	,		SUM(ISNULL(M06_월납P,0))
	,		SUM(ISNULL(M06_수수료,0))
	--,		SUM(ISNULL(M06_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M06_유지) > SUM(M06_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M06_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M06_유지) / SUM(M06_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M07_재적,0))
	,		SUM(ISNULL(M07_위촉,0))
	,		SUM(ISNULL(M07_유실적,0))
	,		SUM(ISNULL(M07_월납P,0))
	,		SUM(ISNULL(M07_수수료,0))
	--,		SUM(ISNULL(M07_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M07_유지) > SUM(M07_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M07_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M07_유지) / SUM(M07_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M08_재적,0))
	,		SUM(ISNULL(M08_위촉,0))
	,		SUM(ISNULL(M08_유실적,0))
	,		SUM(ISNULL(M08_월납P,0))
	,		SUM(ISNULL(M08_수수료,0))
	--,		SUM(ISNULL(M08_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M08_유지) > SUM(M08_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M08_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M08_유지) / SUM(M08_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M09_재적,0))
	,		SUM(ISNULL(M09_위촉,0))
	,		SUM(ISNULL(M09_유실적,0))
	,		SUM(ISNULL(M09_월납P,0))
	,		SUM(ISNULL(M09_수수료,0))
	--,		SUM(ISNULL(M09_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M09_유지) > SUM(M09_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M09_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M09_유지) / SUM(M09_모집)) * 100, 4)
										END
								END
	
	,		SUM(ISNULL(M10_재적,0))
	,		SUM(ISNULL(M10_위촉,0))
	,		SUM(ISNULL(M10_유실적,0))
	,		SUM(ISNULL(M10_월납P,0))
	,		SUM(ISNULL(M10_수수료,0))
	--,		SUM(ISNULL(M10_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M10_유지) > SUM(M10_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M10_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M10_유지) / SUM(M10_모집)) * 100, 4)
										END
								END

	,		SUM(ISNULL(M11_재적,0))
	,		SUM(ISNULL(M11_위촉,0))
	,		SUM(ISNULL(M11_유실적,0))
	,		SUM(ISNULL(M11_월납P,0))
	,		SUM(ISNULL(M11_수수료,0))
	--,		SUM(ISNULL(M11_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M11_유지) > SUM(M11_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M11_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M11_유지) / SUM(M11_모집)) * 100, 4)
										END
								END
	 
	,		SUM(ISNULL(M12_재적,0))
	,		SUM(ISNULL(M12_위촉,0))
	,		SUM(ISNULL(M12_유실적,0))
	,		SUM(ISNULL(M12_월납P,0))
	,		SUM(ISNULL(M12_수수료,0))
	--,		SUM(ISNULL(M12_유지율,0)) / SUM(점포수)
	,		CASE WHEN SUM(M12_유지) > SUM(M12_모집)
								THEN	100
								ELSE	CASE WHEN ISNULL(SUM(M12_유지), 0) = 0 
										THEN 0 
										ELSE ROUND((SUM(M12_유지) / SUM(M12_모집)) * 100, 4)
										END
								END
	
	
	
	FROM	#TEMP_기본자료				A

	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명
 
	-- 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지점 = B.점포코드 
	AND		A.순서 = 1

	/************************************************************************************************************************************************************************************
	 6.최종 결과
	*************************************************************************************************************************************************************************************/

	SELECT * 
	FROM #TEMP_최종결과
	ORDER BY 순서, 레벨
	
END

