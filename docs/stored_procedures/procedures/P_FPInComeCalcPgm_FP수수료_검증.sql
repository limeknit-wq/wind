-- =============================================
-- Author:		BSPARK
-- Create date: 2016.07.29
-- Description: FP수수료 산출(본사)	- 정산대상

--	drop PROCEDURE P_FPInComeCalcPgm_FP수수료_검증
-- EXEC P_FPInComeCalcPgm_FP수수료_검증 '201605', '', '', '110478032', 'ISR103', 0,999,'NO'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPInComeCalcPgm_FP수수료_검증]
 @업적년월		AS	NVARCHAR(6)
,@사원코드		AS	NVARCHAR(10)
,@점포코드		AS  NVARCHAR(10)
,@증권번호		AS	NVARCHAR(20)
,@보험사코드	AS	NVARCHAR(10)
,@회차s			AS	SMALLINT
,@회차e			AS	SMALLINT
,@조회구분      AS	NVARCHAR(3)   -- ALL(전체자료), NO(틀린자료만 조회)

--,@NO_REGIST		AS	NVARCHAR(10)	--사용자

AS
BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드
		PRINT @점포레벨
		PRINT len(@점포레벨)

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END
	
	IF ISNULL(@사원코드,'') = ''   SET @사원코드 = '%' ELSE  SET @사원코드 = @사원코드+'%'
	IF ISNULL(@증권번호,'') = ''   SET @증권번호 = '%' ELSE  SET @증권번호 = @증권번호+'%'
	IF ISNULL(@보험사코드,'') = '' SET @보험사코드 = '%' ELSE  SET @보험사코드 = @보험사코드+'%'
	--IF ISNULL(@회차s,'') = ''       SET @회차s = '%'
	--IF ISNULL(@회차e,'') = ''       SET @회차e = '%'

	IF (@조회구분 = 'ALL')
	BEGIN
	    select 
	    		A.*, 
	    		B.MON_PREMIUM	AS NEW_MON_PREMIUM, 
	    		B.ADT_PREMIUM	AS NEW_ADT_PREMIUM, 
	    		B.K_RATE		AS NEW_K_RATE, 
	    		B.K_PREMIUM		AS NEW_K_PREMIUM,
				B.PAY_RATE		AS NEW_PAY_RATE,
	    		B.PAY_CHARGE	AS NEW_PAY_CHARGE,
	    		B.CD_PAYTYPE	AS NEW_CD_PAYTYPE, 
				B.CONTRACT_ST	AS NEW_CONTRACT_ST,
				B.ISR_CHARGE	AS NEW_ISR_CHARGE,
	    		C.사원명, 
	    		D.NM_TEXT, 
	    		E.점포명,

				(SELECT APPLY_DATE FROM FAV5_BRANCH_ETC_CONFIG WHERE CD_DEPT = E.점포코드) AS 적용시작일자,  --지사/지점 적용시작일자

				(CASE WHEN A.ACCITEMCODE LIKE 'F0%'  THEN PA.YN_TARGET  --신규/유지
				      WHEN A.ACCITEMCODE LIKE 'F20%' THEN RP.YN_TARGET  --부활
					  WHEN A.ACCITEMCODE LIKE 'F30%' THEN RT.YN_TARGET  --환수
					  ELSE '' 
					  END) AS 정산대상여부,

                (CASE WHEN A.ACCITEMCODE LIKE 'F0%'  THEN PA.DT_CONTRACT  --신규/유지
				      WHEN A.ACCITEMCODE LIKE 'F20%' THEN RP.DT_CONTRACT  --부활
					  WHEN A.ACCITEMCODE LIKE 'F30%' THEN RT.DT_CONTRACT  --환수
					  ELSE '' 
					  END) AS 계약일자

	    from FAV5_PREMIUM_EACHDATA_RESULT_KTAMS_검증용			A
	    	left outer join FAV5_PREMIUM_EACHDATA_RESULT		B (NOLOCK) 
	    		on A.ACCYYMM = B.ACCYYMM
				AND A.NO_EMP = B.NO_EMP 
	    		and A.ISRCORPCD = B.ISRCORPCD 
	    		and A.CONTACTNO = B.CONTACTNO 
	    		and A.ACCITEMCODE = B.ACCITEMCODE
	    		and A.LONGSHORT_GB = B.LONGSHORT_GB
	    		and A.CONTRACT_GB = B.CONTRACT_GB
	    		and A.PAIDTIMES = B.PAIDTIMES
	    		--and A.DT_CONTRACT = B.DT_CONTRACT
	    		--and A.CONTRACT_ST = B.CONTRACT_ST
	    	left outer join 사원마스터							C (NOLOCK) on A.NO_EMP = C.사원코드
	    	left outer join IS_ACCCOMPANY_KTAMS_검증용			D on A.CD_BRANCH = D.CD_DEPT
	    	left outer join 점포마스터							E (NOLOCK) on A.CD_BRANCH = E.과거조직코드		--지점
			left outer join 점포마스터							F (NOLOCK) on E.직상점포코드 = F.점포코드		--지사
			left outer join 점포마스터							G (NOLOCK) on F.직상점포코드 = G.점포코드		--본부

			--신규/유지
			LEFT OUTER JOIN FAV5_PREMIUM_PAYDATA_LONGSHORT		PA (NOLOCK) ON A.ACCYYMM      = PA.ACCYYMM       AND A.NO_EMP      = PA.NO_EMP      AND
			                                                                   A.ISRCORPCD    = PA.ISRCORPCD     AND A.CONTACTNO   = PA.CONTACTNO   AND 
																	           A.LONGSHORT_GB = PA.LONGSHORT_GB  AND A.CONTRACT_GB = PA.CONTRACT_GB AND A.PAIDTIMES = PA.PAIDTIMES AND 
																	           A.CONTRACT_ST  = PA.CONTRACT_ST   AND A.ACCITEMCODE LIKE 'F0%'

			--부활
            LEFT OUTER JOIN FAV5_PREMIUM_REPAYDATA_LONGSHORT	RP (NOLOCK) ON A.ACCYYMM      = RP.ACCYYMM       AND A.NO_EMP      = RP.NO_EMP      AND
			                                                                   A.ISRCORPCD    = RP.ISRCORPCD     AND A.CONTACTNO   = RP.CONTACTNO   AND 
																	           A.LONGSHORT_GB = RP.LONGSHORT_GB  AND A.PAIDTIMES   = RP.PAIDTIMES   AND 
																	           A.ACCITEMCODE LIKE 'F20%'
			--환수
            LEFT OUTER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RT (NOLOCK) ON A.ACCYYMM      = RT.ACCYYMM       AND A.NO_EMP      = RT.NO_EMP      AND
			                                                                   A.ISRCORPCD    = RT.ISRCORPCD     AND A.CONTACTNO   = RT.CONTACTNO   AND 
																	           A.LONGSHORT_GB = RT.LONGSHORT_GB  AND A.PAIDTIMES   = RT.PAIDTIMES   AND 
																	           A.ACCITEMCODE LIKE 'F30%'

           
	    where  1=1
	      AND C.정산대상 = 'T'
	      AND A.ACCYYMM   = @업적년월
	      AND A.CONTACTNO LIKE @증권번호
	      AND A.NO_EMP    LIKE @사원코드	  
	      AND A.ISRCORPCD LIKE @보험사코드
		  --AND A.ISRCORPCD LIKE 'ISR1%'    --추후 손보쪽 로직 반영되면... 해당 조건절 제거할 것
	      AND A.PAIDTIMES BETWEEN @회차s AND @회차e
		  AND		(len(@본부코드)=0 OR G.점포코드 = @본부코드)
		  AND		(len(@지사코드)=0 OR F.점포코드 = @지사코드)
		  AND		(len(@지점코드)=0 OR E.점포코드 = @지점코드)
		  -- (수기작업) 이므로 검증시에는 제외함 (※ 추후 FAV5_PREMIUM_PAYDATA_USERWORK 테이블 사용시에는 반영할 것)
		  AND A.ACCITEMCODE NOT IN ('F0103','F2002','F3002')  -- 계약관리수수료II, 부활수수료(수작업), 환수수수료(수작업)  

        ORDER BY A.ISRCORPCD, A.ACCITEMCODE, A.CONTACTNO, A.PAIDTIMES
    END
	ELSE IF (@조회구분 = 'NO')
	BEGIN
	    select 
	    		A.*, 
	    		B.MON_PREMIUM	AS NEW_MON_PREMIUM, 
	    		B.ADT_PREMIUM	AS NEW_ADT_PREMIUM, 
	    		B.K_RATE		AS NEW_K_RATE, 
	    		B.K_PREMIUM		AS NEW_K_PREMIUM,
				B.PAY_RATE		AS NEW_PAY_RATE,
	    		B.PAY_CHARGE	AS NEW_PAY_CHARGE,
	    		B.CD_PAYTYPE	AS NEW_CD_PAYTYPE, 
				B.CONTRACT_ST	AS NEW_CONTRACT_ST,
				B.ISR_CHARGE	AS NEW_ISR_CHARGE,
	    		C.사원명, 
	    		D.NM_TEXT, 
	    		E.점포명,

				(SELECT APPLY_DATE FROM FAV5_BRANCH_ETC_CONFIG WHERE CD_DEPT = E.점포코드) AS 적용시작일자,  --지사/지점 적용시작일자

				(CASE WHEN A.ACCITEMCODE LIKE 'F0%'  THEN PA.YN_TARGET  --신규/유지
				      WHEN A.ACCITEMCODE LIKE 'F20%' THEN RP.YN_TARGET  --부활
					  WHEN A.ACCITEMCODE LIKE 'F30%' THEN RT.YN_TARGET  --환수
					  ELSE '' 
					  END) AS 정산대상여부,

                (CASE WHEN A.ACCITEMCODE LIKE 'F0%'  THEN PA.DT_CONTRACT  --신규/유지
				      WHEN A.ACCITEMCODE LIKE 'F20%' THEN RP.DT_CONTRACT  --부활
					  WHEN A.ACCITEMCODE LIKE 'F30%' THEN RT.DT_CONTRACT  --환수
					  ELSE '' 
					  END) AS 계약일자

	    from FAV5_PREMIUM_EACHDATA_RESULT_KTAMS_검증용			A
	    	left outer join FAV5_PREMIUM_EACHDATA_RESULT		B (NOLOCK)		-- select * from FAV5_PREMIUM_EACHDATA_RESULT where ISRCORPCD = 'ISR102'
	    		on A.ACCYYMM = B.ACCYYMM
				AND A.NO_EMP = B.NO_EMP 
	    		and A.ISRCORPCD = B.ISRCORPCD 
	    		and A.CONTACTNO = B.CONTACTNO 
	    		and A.ACCITEMCODE = B.ACCITEMCODE
	    		and A.LONGSHORT_GB = B.LONGSHORT_GB
	    		and A.CONTRACT_GB = B.CONTRACT_GB
	    		and A.PAIDTIMES = B.PAIDTIMES
	    		--and A.DT_CONTRACT = B.DT_CONTRACT
	    		--and A.CONTRACT_ST = B.CONTRACT_ST
	    	left outer join 사원마스터							C (NOLOCK) on A.NO_EMP = C.사원코드
	    	left outer join IS_ACCCOMPANY_KTAMS_검증용			D (NOLOCK) on A.CD_BRANCH = D.CD_DEPT			
	    	left outer join 점포마스터							E (NOLOCK) on A.CD_BRANCH = E.과거조직코드		--지점
			left outer join 점포마스터							F (NOLOCK) on E.직상점포코드 = F.점포코드		--지사
			left outer join 점포마스터							G (NOLOCK) on F.직상점포코드 = G.점포코드		--본부
			
			--신규/유지
			LEFT OUTER JOIN FAV5_PREMIUM_PAYDATA_LONGSHORT		PA (NOLOCK) ON A.ACCYYMM      = PA.ACCYYMM       AND A.NO_EMP      = PA.NO_EMP      AND
			                                                                   A.ISRCORPCD    = PA.ISRCORPCD     AND A.CONTACTNO   = PA.CONTACTNO   AND 
																	           A.LONGSHORT_GB = PA.LONGSHORT_GB  AND A.CONTRACT_GB = PA.CONTRACT_GB AND A.PAIDTIMES = PA.PAIDTIMES AND 
																	           A.CONTRACT_ST  = PA.CONTRACT_ST   AND A.ACCITEMCODE LIKE 'F0%'

			--부활
            LEFT OUTER JOIN FAV5_PREMIUM_REPAYDATA_LONGSHORT	RP (NOLOCK) ON A.ACCYYMM      = RP.ACCYYMM       AND A.NO_EMP      = RP.NO_EMP      AND
			                                                                   A.ISRCORPCD    = RP.ISRCORPCD     AND A.CONTACTNO   = RP.CONTACTNO   AND 
																	           A.LONGSHORT_GB = RP.LONGSHORT_GB  AND A.PAIDTIMES   = RP.PAIDTIMES   AND 
																	           A.ACCITEMCODE LIKE 'F20%'
			--환수
            LEFT OUTER JOIN FAV5_PREMIUM_RETURNDATA_LONGSHORT	RT (NOLOCK) ON A.ACCYYMM      = RT.ACCYYMM       AND A.NO_EMP      = RT.NO_EMP      AND
			                                                                   A.ISRCORPCD    = RT.ISRCORPCD     AND A.CONTACTNO   = RT.CONTACTNO   AND 
																	           A.LONGSHORT_GB = RT.LONGSHORT_GB  AND A.PAIDTIMES   = RT.PAIDTIMES   AND 
																	           A.ACCITEMCODE LIKE 'F30%'

	    where  1=1
	      AND C.정산대상 = 'T'
	      AND A.ACCYYMM   = @업적년월
	      AND A.CONTACTNO LIKE @증권번호
	      AND A.NO_EMP    LIKE @사원코드	  
	      AND A.ISRCORPCD LIKE @보험사코드
		  --AND A.ISRCORPCD LIKE 'ISR1%'    --추후 손보쪽 로직 반영되면... 해당 조건절 제거할 것
	      AND A.PAIDTIMES BETWEEN @회차s AND @회차e
		  AND A.PAY_CHARGE - ISNULL(B.PAY_CHARGE,0) <> 0
		  AND		(len(@본부코드)=0 OR G.점포코드 = @본부코드)
		  AND		(len(@지사코드)=0 OR F.점포코드 = @지사코드)
		  AND		(len(@지점코드)=0 OR E.점포코드 = @지점코드)

		  -- (수기작업) 이므로 검증시에는 제외함 (※ 추후 FAV5_PREMIUM_PAYDATA_USERWORK 테이블 사용시에는 반영할 것)
		  AND A.ACCITEMCODE NOT IN ('F0103','F2002','F3002')  -- 계약관리수수료II, 부활수수료(수작업), 환수수수료(수작업) 
		   
       ORDER BY A.ISRCORPCD, A.ACCITEMCODE, A.CONTACTNO, A.PAIDTIMES
    END
END

