
/*******************************************************************************
-- Author:		백성흠
-- Create date: 2019.01.30
-- Description:	지급기준 환경 설정(본사) 조회
-- gbn==>	A2: 배치작업
--			A3: 정산및마감 예정일 
--			A4: 지사 수수료 종류

-- drop PROCEDURE P_PayStandardSetPgm_지급기준환경설정_본사_조회_MFS
********************************************************************************/
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_조회_MFS]
@gbn			AS  NVARCHAR(10)	=''
,@grd			AS	NVARCHAR(2)		=''
,@batch			AS	NVARCHAR(10)	=''	-- A1.배치작업
,@sdate			AS	NVARCHAR(8)		=''	
,@edate			AS	NVARCHAR(8)		=''	
,@CD_DEPT		AS	NVARCHAR(10)	=''	-- 조직코드(점포코드)
,@NO_EMP		AS	NVARCHAR(10)	=''	-- 사원코드
								 
,@ISRCORPCD		AS	NVARCHAR(10)	=''	-- 원수사코드
,@GB_FILTER		AS	NVARCHAR(20)	=''	-- 필터
,@NM_PAYTYPE	AS	NVARCHAR(100)	=''	-- 타입
								 
,@YYMM			AS	NVARCHAR(8)		=''	-- 년월
,@KAPPLY_YYMM	AS	NVARCHAR(8)		=''
									 
,@등급타입		AS	NVARCHAR(10)	=''	-- F0209 팀장ov

,@업적구간시작	AS	NVARCHAR(100)	= ''
,@업적구간종료	AS	NVARCHAR(100)	= ''
,@지급구분      AS	NVARCHAR(20)	= ''
,@수수료코드    AS	NVARCHAR(10)	= ''
AS


DECLARE @직상점포코드 VARCHAR(10 )= '',         
		@OV점포코드   VARCHAR(10) = ''

		
BEGIN
	
	SET NOCOUNT ON;


	/************************************************************************************************************************************************************************************
	   A1.정산마감 
	*************************************************************************************************************************************************************************************/
	
	IF @gbn = 'A1' -- 정산마감
		BEGIN
			--정산마감
			SELECT	FA.ACCYYMM
			,		FA.CD_BRANCH
			,		FA.YN_DISPLAY
			,		FA.YN_ROWDATA
			,		FA.YN_CLOSEBTN
			,		FA.YN_CLOSE
			,		''			AS YN_DISPLAY_S
			,		''			AS YN_ROWDATA_S
			,		''			AS YN_CLOSEBTN_S
			,		''			AS YN_CLOSE_S

			FROM	FAV5_ACCOUNT_CLOSE				FA
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@CD_DEPT,@YYMM) BR ON  FA.CD_BRANCH = BR.점포코드
					--LEFT OUTER JOIN OG_DEPTCLASS	BR	ON	BR.DT_REORG = @YYMM AND FA.CD_BRANCH = BR.CD_DEPT
					--LEFT OUTER JOIN OG_DEPTCLASS	DV	ON	DV.DT_REORG = @YYMM AND BR.CD_DIVISION = DV.CD_DEPT
					--LEFT OUTER JOIN OG_DEPTCLASS	RG	ON	RG.DT_REORG = @YYMM AND DV.CD_DIVISION = RG.CD_DEPT
					--LEFT OUTER JOIN 점포마스터			BRa	ON	FA.CD_BRANCH = BRa.점포코드
					--LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드
					--LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드
			WHERE	FA.ACCYYMM = @YYMM

			--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
			--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
			--AND		(len(@지점코드)=0 OR BRa.점포코드 = @지점코드)
		
			ORDER BY BR.순서1
		END

	/************************************************************************************************************************************************************************************
	   A2.배치작업 
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'A2' -- 배치작업
		BEGIN
			SELECT	DT_SCHEDULE -- 작업예정일자
					, CD_PROC	-- 배치작업
					, ACCYYMM	-- 실행업적년월
					, S_PAIDTIMES	-- 회차시작
					, E_PAIDTIMES	-- 회차종료
					, CONVERT(NVARCHAR(22), S_WORK, 120) as S_WORK
					, CONVERT(NVARCHAR(22), E_WORK, 120) as E_WORK
					, YN_SUCCESS -- 작업결과 
			FROM	FAV5_BATCH_AUTOEXEC
			WHERE	1=1
			AND		(len(@batch)=0 OR CD_PROC = @batch)
			AND		DT_SCHEDULE BETWEEN (CASE WHEN @sdate = '' THEN '19000101' ELSE @sdate END)
								AND		(CASE WHEN @sdate = '' THEN '99991231' ELSE @edate END)
			ORDER BY DT_SCHEDULE
			
		END
	
	/************************************************************************************************************************************************************************************
	   A3.정산및마감 예정일
	*************************************************************************************************************************************************************************************/

	ELSE if @gbn = 'A3' -- 정산및마감 예정일
		begin
			select	ACCYYMM, DT_SCHEDULE, YN_STATUS, ACC_SCHEDULE
			from	FAV5_ACCFINISH_STATUS
			where	1=1
			and		ACCYYMM between @sdate and @edate
			order by ACCYYMM
		end
	
	/************************************************************************************************************************************************************************************
	   A4.지사 수수료 종류
	*************************************************************************************************************************************************************************************/

	ELSE if @gbn = 'A4' -- 지사 수수료 종류
		begin
			SELECT	A4.CD_DEPT, CASE WHEN A4.CD_DEPT = '0000000001' THEN 'OOGA' ELSE a.점포명 END as 점포명, A4.ACCITEMCODE, A4.APPLY_YN
			FROM	FAV5_ACCOUNT_ITEM_DEFINE as A4 join 점포마스터 a on A4.CD_DEPT = a.점포코드 and a.사용여부 ='T'
			where	A4.CD_DEPT = @CD_DEPT
		end
	
	/************************************************************************************************************************************************************************************
	   A4_1.지사 수수료 계산 순서
	*************************************************************************************************************************************************************************************/

	ELSE if @gbn = 'A4_1' -- 지사 수수료 계산순서
		begin
			DECLARE @VER as INT
			SELECT @VER = MAX(VER) FROM FAV5_ACCOUNT_ITEM_ORDER

			SELECT	A41.RUNORDER, A41.VER, A41.ACCITEMCODE, A41.EFFDATE
			FROM	FAV5_ACCOUNT_ITEM_ORDER as A41
			WHERE   VER = @VER
			ORDER BY RUNORDER

		end
	
	/************************************************************************************************************************************************************************************
	   A5.정산대상 FP
	*************************************************************************************************************************************************************************************/

	ELSE if @gbn = 'A5' -- 정산대상 FP
		begin
			select	b.점포명, A5.사원코드 AS NO_EMP, A5.사원명
					, CASE WHEN  A5.퇴직여부 = 'T' THEN '퇴사' ELSE '재직' END	AS 퇴직여부
					, c.계좌번호 as ACCOUNTNUM, c.은행코드 as BANKNM, c.예금주 AS DEPOSITOR, A5.정산대상 AS ACCTARGETYN, A5.분급대상여부 AS DIVTARGETYN, A5.활동여부 AS STANDARDYN
			from	사원마스터 A5
					left outer join 사원_계좌정보 c (nolock) on A5.사원코드 = c.사원코드 and c.계좌구분 = '01' 
					INNER JOIN F_ORG_TopDown(@CD_DEPT) b on A5.점포코드 = b.점포코드 			 
			where	A5.사원코드 like @NO_EMP+'%'
			--and		ISNULL(A5.정산대상,'') <> ''				-- 정산대상 미설정 제외
			order by b.순서1, A5.사원명
		end


	/************************************************************************************************************************************************************************************
	   A6.정산대상 점포
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'A6' -- 정산대상 점포
		BEGIN
			select	A6.CD_DEPT, A6.YN_ACCOUNT, A6.YN_ACCOUNT_V4, A6.YN_BATCH, A6.YN_BATCH_V4, CONVERT(NVARCHAR(22), A6.DT_MODIFY, 120)	AS 최근변경시간
			from	FAV5_ACCOUNT_BRANCH_CONFIG A6 
				INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) C on A6.CD_DEPT = C.점포코드
			ORDER BY C.순서1
		END
	
	/************************************************************************************************************************************************************************************
	   B1.모집성과계약관리
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'B1' -- 모집성과계약관리
		BEGIN
			SELECT	B1.CD_DEPT
			,		B1.CD_PAYTYPE
			,		ISNULL(B1.GB_FILTER, '')	AS GB_FILTER
			,		B1.NM_PAYTYPE

			,		B1.ISRCORPCD
			,		B1.BOJONG_CODE
			,		B1.KAPPLY_YYMM
			,		B1.K_RATE * 100			AS K_RATE
			,		B1.A_RATE * 100			AS A_RATE
			,		B1.DELAY_RATE * 100		AS DELAY_RATE
			,		B1.REPAY_RATE * 100		AS REPAY_RATE
			,		B1.ISRCVT_RATE * 100	AS ISRCVT_RATE
			,		B1.CVT_GUBUN
			,		B1.YN_OVERPREMIUM

			,		B1.RATE01 * 100			AS RATE01
			,		B1.RATE01_SUNGGA * 100	AS RATE01_SUNGGA
			,		B1.RATE01_PREPAY * 100	AS RATE01_PREPAY
			
			,		B1.RATE02 * 100		AS RATE02
			,		B1.RATE03 * 100		AS RATE03
			,		B1.RATE04 * 100		AS RATE04
			,		B1.RATE05 * 100		AS RATE05
			,		B1.RATE06 * 100		AS RATE06
			,		B1.RATE07 * 100		AS RATE07
			,		B1.RATE08 * 100		AS RATE08
			,		B1.RATE09 * 100		AS RATE09
			,		B1.RATE10 * 100		AS RATE10
			,		B1.RATE11 * 100		AS RATE11
			,		B1.RATE12 * 100		AS RATE12
			,		B1.RATE13 * 100		AS RATE13
			,		B1.RATE14 * 100		AS RATE14
			,		B1.RATE15 * 100		AS RATE15
			,		B1.RATE16 * 100		AS RATE16
			,		B1.RATE17 * 100		AS RATE17
			,		B1.RATE18 * 100		AS RATE18
			,		B1.RATE19 * 100		AS RATE19
			,		B1.RATE20 * 100		AS RATE20
			,		B1.RATE21 * 100		AS RATE21
			,		B1.RATE22 * 100		AS RATE22
			,		B1.RATE23 * 100		AS RATE23
			,		B1.RATE24 * 100		AS RATE24
			,		B1.RATE25 * 100		AS RATE25
			,		B1.RATE26 * 100		AS RATE26
			,		B1.RATE27 * 100		AS RATE27
			,		B1.RATE28 * 100		AS RATE28
			,		B1.RATE29 * 100		AS RATE29
			,		B1.RATE30 * 100		AS RATE30
			,		B1.RATE31 * 100		AS RATE31
			,		B1.RATE32 * 100		AS RATE32
			,		B1.RATE33 * 100		AS RATE33
			,		B1.RATE34 * 100		AS RATE34
			,		B1.RATE35 * 100		AS RATE35
			,		B1.RATE36 * 100		AS RATE36
			
			,		RATE_TOTAL	=	B1.RATE01 * 100
								+	B1.RATE01_SUNGGA * 100
								+	B1.RATE01_PREPAY * 100
								+	B1.RATE02 * 100
								+	B1.RATE03 * 100
								+	B1.RATE04 * 100
								+	B1.RATE05 * 100
								+	B1.RATE06 * 100
								+	B1.RATE07 * 100
								+	B1.RATE08 * 100
								+	B1.RATE09 * 100
								+	B1.RATE10 * 100
								+	B1.RATE11 * 100
								+	B1.RATE12 * 100
								+	B1.RATE13 * 100
								+	B1.RATE14 * 100
								+	B1.RATE15 * 100
								+	B1.RATE16 * 100
								+	B1.RATE17 * 100
								+	B1.RATE18 * 100
								+	B1.RATE19 * 100
								+	B1.RATE20 * 100
								+	B1.RATE21 * 100
								+	B1.RATE22 * 100
								+	B1.RATE23 * 100
								+	B1.RATE24 * 100
								+	B1.RATE25 * 100
								+	B1.RATE26 * 100
								+	B1.RATE27 * 100
								+	B1.RATE28 * 100
								+	B1.RATE29 * 100
								+	B1.RATE30 * 100
								+	B1.RATE31 * 100
								+	B1.RATE32 * 100
								+	B1.RATE33 * 100
								+	B1.RATE34 * 100
								+	B1.RATE35 * 100
								+	B1.RATE36 * 100

			FROM	FAV5_PAYRATE_TABLE_F01 B1
			WHERE	(len(@ISRCORPCD)=0 OR B1.ISRCORPCD LIKE @ISRCORPCD+'%')
			AND		(len(@GB_FILTER)=0 OR B1.GB_FILTER LIKE @GB_FILTER+'%')
			AND		(len(@NM_PAYTYPE)=0 OR B1.NM_PAYTYPE LIKE @NM_PAYTYPE+'%')
			AND		B1.CD_DEPT = @CD_DEPT
			ORDER BY KAPPLY_YYMM, ISRCORPCD, BOJONG_CODE, CD_PAYTYPE
		END
	
	/************************************************************************************************************************************************************************************
	   B2.성과수수료
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'B2'  
		BEGIN
			IF @grd = 'M'-- 성과수수료
				SELECT	A.CD_DEPT, A.KAPPLY_YYMM, A.YN_USE
				FROM	FAV5_STANDARD_APPLY A (NOLOCK)	
						INNER JOIN F_ORG_TopDown(@CD_DEPT) B ON A.CD_DEPT = B.점포코드
				ORDER BY KAPPLY_YYMM DESC	

			IF @grd = 'DT' -- 성과수수료 지급테이블 
				SELECT	PR.KAPPLY_YYMM
				,		PR.SEQNO
				,		PR.CD_DEPT
				,		PR.S_AMOUNT
				,		PR.E_AMOUNT

				,		PR.OPER_FIELD1
				,		CASE WHEN PR.OPER_FIELD1 IN ('+','-') THEN PR.OPER_VALUE1 ELSE PR.OPER_VALUE1 * 100 END	AS OPER_VALUE1
				,		PR.OPER_FIELD2
				,		CASE WHEN PR.OPER_FIELD2 IN ('+','-') THEN PR.OPER_VALUE2 ELSE PR.OPER_VALUE2 * 100 END	AS OPER_VALUE2

				FROM	FAV5_STANDARD_PAYRATE	PR

				WHERE	PR.KAPPLY_YYMM = @KAPPLY_YYMM
				AND		PR.CD_DEPT	   = @CD_DEPT

				ORDER BY PR.SEQNO
				
		END
				

	/************************************************************************************************************************************************************************************
	   F01.수수료 회차별 (유지) 지급규정
    PaymentType : Commission 만 존재함
    PaymentType : 1(일반),2(고액),3(본인), 4(분급대상자)
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'F01'
	BEGIN
	    IF @수수료코드 IN ('undefined', NULL,'A') SET @수수료코드 = ''
		IF @지급구분   IN ('undefined', NULL,'A') SET @지급구분 = ''
		
		SELECT  A.일련번호,A.점포코드,S3.점포명 AS 본부명,A.적용년월시작,A.적용년월종료,A.수수료코드
		       ,B.NM_CODE AS 수수료명,A.지급구분
			   ,(CASE WHEN A.지급구분 = '1' THEN '일반' 
				      WHEN A.지급구분 = '2' THEN '고액'
					  WHEN A.지급구분 = '3' THEN '본인'
					  WHEN A.지급구분 = '4' THEN '분급'
					  END) AS 지급구분명
				,A.업적구간시작
				,A.업적구간종료
				,A.지급율				
				,'F' AS	변경여부				
		   FROM Pay_회차별유지지급율 A (NOLOCK)
			    INNER JOIN SY_HRCODE B (NOLOCK) ON B.CL_CODE = 'IS900' AND A.수수료코드 = B.CD_CODE
			    LEFT OUTER JOIN 점포마스터 S3 (NOLOCK) ON A.점포코드 = S3.점포코드
		  WHERE	A.점포코드 = @CD_DEPT
		    AND	@YYMM BETWEEN A.적용년월시작 AND A.적용년월종료			
			AND  (CASE WHEN @수수료코드 = '' THEN '1' ELSE A.수수료코드 END)
			   = (CASE WHEN @수수료코드 = '' THEN '1' ELSE @수수료코드  END)
			AND (CASE WHEN @지급구분 = '' THEN '1' ELSE A.지급구분 END)
			  = (CASE WHEN @지급구분 = '' THEN '1' ELSE @지급구분  END)
          ORDER BY A.지급구분, A.업적구간시작, A.업적구간종료
	END

	/************************************************************************************************************************************************************************************
	   F2.수수료별 기준유지율
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'F2' 
		BEGIN
		    IF @수수료코드 IN ('undefined', NULL,'A') SET @수수료코드 = ''
			IF @지급구분   IN ('undefined', NULL,'A') SET @지급구분 = ''   --seed구분

			SELECT	F3.일련번호, F3.점포코드, F3.적용년월시작, F3.적용년월종료, F3.수수료코드, F3.seed구분, F3.업적구간시작, F3.업적구간종료
			        ,F3.지급율
					,S3.점포명   AS 본부명
					,BB.NM_CODE  AS 수수료명					
					,'F'		 AS	변경여부
			FROM	Pay_수수료기준유지율 F3 (NOLOCK)
					LEFT OUTER JOIN SY_HRCODE   BB ON BB.CL_CODE = 'IS900' AND F3.수수료코드 = BB.CD_CODE
					LEFT OUTER JOIN 점포마스터  S3 (NOLOCK) ON  F3.점포코드 = S3.점포코드					
			WHERE	F3.점포코드 = @CD_DEPT
			AND     @YYMM BETWEEN F3.적용년월시작 AND F3.적용년월종료
			AND     (CASE WHEN @수수료코드 = '' THEN '1' ELSE F3.수수료코드 END)
			      = (CASE WHEN @수수료코드 = '' THEN '1' ELSE @수수료코드  END)
			AND     (CASE WHEN @지급구분 = '' THEN '1' ELSE F3.seed구분 END)
			      = (CASE WHEN @지급구분 = '' THEN '1' ELSE @지급구분  END)
			ORDER BY F3.수수료코드, S3.점포코드, F3.seed구분, F3.적용년월시작, F3.적용년월종료, F3.업적구간시작
		END

	/************************************************************************************************************************************************************************************
	   F3.수수료별 유지가감율
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'F3' 
		BEGIN
		    IF @수수료코드 IN ('undefined', NULL,'A') SET @수수료코드 = ''
			IF @지급구분   IN ('undefined', NULL,'A') SET @지급구분 = ''   --seed구분

			SELECT	F3.일련번호, F3.점포코드, F3.적용년월시작, F3.적용년월종료, F3.수수료코드, F3.seed구분, F3.업적구간시작, F3.업적구간종료
			        ,F3.지급율
					,S3.점포명   AS 본부명
					,BB.NM_CODE  AS 수수료명					
					,'F'		 AS	변경여부
			FROM	Pay_수수료유지가감율 F3 (NOLOCK)
					LEFT OUTER JOIN SY_HRCODE   BB ON BB.CL_CODE = 'IS900' AND F3.수수료코드 = BB.CD_CODE
					LEFT OUTER JOIN 점포마스터  S3 (NOLOCK) ON  F3.점포코드 = S3.점포코드					
			WHERE	F3.점포코드 = @CD_DEPT
			AND     @YYMM BETWEEN F3.적용년월시작 AND F3.적용년월종료
			AND     (CASE WHEN @수수료코드 = '' THEN '1' ELSE F3.수수료코드 END)
			      = (CASE WHEN @수수료코드 = '' THEN '1' ELSE @수수료코드  END)
			AND     (CASE WHEN @지급구분 = '' THEN '1' ELSE F3.seed구분 END)
			      = (CASE WHEN @지급구분 = '' THEN '1' ELSE @지급구분  END)
			ORDER BY F3.수수료코드, S3.점포코드, F3.seed구분, F3.적용년월시작, F3.적용년월종료, F3.업적구간시작
		END

	/************************************************************************************************************************************************************************************
	   F4.수수료 직책별 성과지급율
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'F4' 
		BEGIN
		    IF @수수료코드 IN ('undefined', NULL,'A') SET @수수료코드 = ''

			SELECT	F5.일련번호, F5.점포코드, F5.적용년월시작, F5.적용년월종료, F5.수수료코드, F5.직책코드, F5.업적구간시작, F5.업적구간종료
			        ,F5.지급율
					,S3.점포명   AS 본부명
					,BB.NM_CODE  AS 수수료명
					,S4.권한명   AS 직책명
					,'F'		 AS	변경여부
			FROM	Pay_수수료직책별성과지급율 F5 (NOLOCK)
					LEFT OUTER JOIN SY_HRCODE   BB ON BB.CL_CODE = 'IS900' AND F5.수수료코드 = BB.CD_CODE
					LEFT OUTER JOIN 점포마스터  S3 (NOLOCK) ON  F5.점포코드 = S3.점포코드
					LEFT OUTER JOIN SY_권한관리 S4 (NOLOCK) ON  F5.직책코드 = S4.권한코드
			WHERE	F5.점포코드 = @CD_DEPT
			AND     @YYMM BETWEEN F5.적용년월시작 AND F5.적용년월종료
			AND     (CASE WHEN @수수료코드 = '' THEN '1' ELSE F5.수수료코드 END)
			      = (CASE WHEN @수수료코드 = '' THEN '1' ELSE @수수료코드  END)
			AND     (CASE WHEN @지급구분 = '' THEN '1' ELSE F5.직책코드 END)
			      = (CASE WHEN @지급구분 = '' THEN '1' ELSE @지급구분  END)
			ORDER BY F5.수수료코드, S3.점포코드, F5.직책코드, F5.적용년월시작, F5.적용년월종료, F5.업적구간시작
		END

	/************************************************************************************************************************************************************************************
	   F5.수수료별 성과지급율
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'F5' 
		BEGIN
		    IF @수수료코드 IN ('undefined', NULL,'A') SET @수수료코드 = ''

			SELECT	F5.일련번호, F5.점포코드, F5.적용년월시작, F5.적용년월종료, F5.수수료코드, F5.업적구간시작, F5.업적구간종료
			        ,F5.지급율
					,S3.점포명   AS 본부명
					,BB.NM_CODE  AS 수수료명					
					,'F'		 AS	변경여부
			FROM	Pay_수수료성과지급율 F5 (NOLOCK)
					LEFT OUTER JOIN SY_HRCODE   BB ON BB.CL_CODE = 'IS900' AND F5.수수료코드 = BB.CD_CODE
					LEFT OUTER JOIN 점포마스터  S3 (NOLOCK) ON  F5.점포코드 = S3.점포코드
			WHERE	F5.점포코드 = @CD_DEPT
			AND     @YYMM BETWEEN F5.적용년월시작 AND F5.적용년월종료
			AND     (CASE WHEN @수수료코드 = '' THEN '1' ELSE F5.수수료코드 END)
			      = (CASE WHEN @수수료코드 = '' THEN '1' ELSE @수수료코드  END)
            AND    F5.수수료코드 NOT IN ('MT00013','MT00014') --타생보M.B(MT00013),타생보TA(MT00014) 제외
			ORDER BY F5.수수료코드, S3.점포코드,F5.적용년월시작, F5.적용년월종료, F5.업적구간시작
		END

	/************************************************************************************************************************************************************************************
	   F6.수수료별 시책기준지급율
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'F6' 
		BEGIN
		    IF @수수료코드 IN ('undefined', NULL,'A') SET @수수료코드 = ''

			SELECT	F5.일련번호, F5.점포코드, F5.적용년월시작, F5.적용년월종료, F5.수수료코드, F5.업적구간시작, F5.업적구간종료
			        ,F5.업적차월시작, F5.업적차월종료, F5.지급액
					,S3.점포명   AS 본부명
					,BB.NM_CODE  AS 수수료명					
					,'F'		 AS	변경여부
			FROM	Pay_수수료시책기준지급율 F5 (NOLOCK)
					LEFT OUTER JOIN SY_HRCODE   BB ON BB.CL_CODE = 'IS900' AND F5.수수료코드 = BB.CD_CODE
					LEFT OUTER JOIN 점포마스터  S3 (NOLOCK) ON  F5.점포코드 = S3.점포코드
			WHERE	F5.점포코드 = @CD_DEPT
			AND     @YYMM BETWEEN F5.적용년월시작 AND F5.적용년월종료
			AND     (CASE WHEN @수수료코드 = '' THEN '1' ELSE F5.수수료코드 END)
			      = (CASE WHEN @수수료코드 = '' THEN '1' ELSE @수수료코드  END)
			ORDER BY F5.수수료코드, S3.점포코드,F5.적용년월시작, F5.적용년월종료, F5.업적구간시작
		END

	/************************************************************************************************************************************************************************************
	   F0101.수수료 회차별 (유지) 지급규정
    PaymentType : Commission 만 존재함
    PaymentType : 1(일반),2(고액),3(본인), 4(분급대상자)
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'F0101'
	BEGIN
		IF @지급구분 IN ('undefined', NULL,'A') SET @지급구분 = ''

		IF @grd = 'H'	-- 규정이력
		BEGIN
			SELECT	A.점포코드
			,		A.적용년월시작
			,		A.적용년월종료
			,		B.CD_CODE		AS 수수료코드
			,		MAX(B.NM_CODE)  AS 수수료명
			FROM	Pay_회차별유지지급율 A (NOLOCK)
					INNER JOIN SY_HRCODE B ON B.CL_CODE = 'IS900' AND A.수수료코드 = B.CD_CODE
			WHERE	A.점포코드 = @CD_DEPT
			AND		A.수수료코드 = @등급타입
			AND     A.지급구분 NOT IN ('3')
			AND     (CASE WHEN @지급구분 = '' THEN '1' ELSE A.지급구분 END)
			      = (CASE WHEN @지급구분 = '' THEN '1' ELSE @지급구분  END)
			GROUP BY A.점포코드, A.적용년월시작, A.적용년월종료, B.CD_CODE
			ORDER BY A.적용년월시작 DESC
		END

		ELSE IF @grd = 'L' -- 회사규정  
		BEGIN
				SELECT  A.일련번호
				,		A.점포코드
				,       S3.점포명 AS 본부명
				,		A.적용년월시작
				,		A.적용년월종료
				,		A.수수료코드
				,		B.NM_CODE        AS 수수료명
				,		A.지급구분
				,		(CASE WHEN A.지급구분 = '1' THEN '일반' 
				              WHEN A.지급구분 = '2' THEN '고액'
							  WHEN A.지급구분 = '3' THEN '본인'
							  WHEN A.지급구분 = '4' THEN '분급'
							  END) AS 지급구분명
				,		A.업적구간시작
				,		A.업적구간종료
				,		A.지급율				
				,		'F'				AS	변경여부				
				FROM	Pay_회차별유지지급율 A (NOLOCK)
				        INNER JOIN SY_HRCODE B (NOLOCK) ON B.CL_CODE = 'IS900' AND A.수수료코드 = B.CD_CODE
						LEFT OUTER JOIN 점포마스터 S3 (NOLOCK) ON A.점포코드 = S3.점포코드
				WHERE	A.점포코드 = @CD_DEPT
				AND		A.적용년월시작 = @sdate
				AND		A.적용년월종료 = @edate
				AND		A.수수료코드 = @등급타입
			    AND     (CASE WHEN @지급구분 = '' THEN '1' ELSE A.지급구분 END)
			          = (CASE WHEN @지급구분 = '' THEN '1' ELSE @지급구분  END)
				ORDER BY A.지급구분, A.업적구간시작, A.업적구간종료
		END
		/*
		--MFS GA : 해당 로직 사용하지 않음
		ELSE IF @grd = 'S' --상세조회(기본자료가 없을 경우...회사자료 조회)
		BEGIN
			  
				SELECT  A.일련번호
				,		A.점포코드
				,       S3.점포명 AS 본부명
				,		A.적용년월시작
				,		A.적용년월종료
				,		A.수수료코드
				,		B.NM_CODE        AS 수수료명
				,		A.지급구분
				,		(CASE WHEN A.지급구분 = '1' THEN '일반' 
				              WHEN A.지급구분 = '2' THEN '고액'
							  WHEN A.지급구분 = '3' THEN '기타3'  --사용X
							  WHEN A.지급구분 = '4' THEN '기타4'  --사용X
							  END) AS 지급구분명
				,		A.업적구간시작
				,		A.업적구간종료
				,		A.지급율
				
				,		'F'				AS	변경여부				
				FROM	Pay_회차별유지지급율 A (NOLOCK)
				        INNER JOIN SY_HRCODE B (NOLOCK) ON B.CL_CODE = 'IS900' AND A.수수료코드 = B.CD_CODE
						LEFT OUTER JOIN 점포마스터 S3 (NOLOCK) ON A.점포코드 = S3.점포코드
				WHERE	A.점포코드 = '0000000001' --회사코드
				AND		@YYMM BETWEEN A.적용년월시작 AND A.적용년월종료 
				AND		A.수수료코드 = @등급타입
				AND     A.지급구분 NOT IN ('3','4')
				ORDER BY A.지급구분, A.업적구간시작, A.업적구간종료
		END
		*/
	END


	/************************************************************************************************************************************************************************************
	   F0209.팀장OV 지급규정
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'F0209' -- 팀장OV 지급규정
	BEGIN
		 
		IF @grd = 'H'	-- 규정이력
		BEGIN
			SELECT	A.점포코드
			,		A.적용년월시작
			,		A.적용년월종료
			,		B.NM_CODE		AS 등급
			,		B.CD_CODE		AS 등급코드 
			

			
			FROM	FAV5_OV_PAYRATE A
					inner join SY_HRCODE B on B.CL_CODE = 'IS892' AND A.등급타입 = B.CD_CODE
					 
			
			WHERE	A.점포코드 = @CD_DEPT
			--AND		A.등급타입 = @등급타입

			GROUP BY A.점포코드, A.적용년월시작, A.적용년월종료 , B.NM_CODE ,B.CD_CODE	
			ORDER BY A.적용년월시작 DESC

		END

		ELSE IF @grd = 'L' -- 회사규정  
		BEGIN
			
				SELECT  A.일련번호		AS SEQNO
				,		A.점포코드
				,		A.적용년월시작
				,		A.적용년월종료
				,		A.구분
				,		A.등급타입
				,		A.업적구간시작
				,		A.업적구간종료
				,		A.지급율
				,		'F'				AS	변경여부
				
				FROM	FAV5_OV_PAYRATE	A
				
				WHERE	A.점포코드 = @CD_DEPT
				AND		A.적용년월시작 = @sdate
				AND		A.적용년월종료 = @edate
				AND		A.등급타입 = @등급타입
			
		END

		ELSE IF @grd = 'S' 
		BEGIN

			while(isnull(@OV점포코드,'') = '')  
			  begin
			          
			             select @OV점포코드 = A.점포코드 
			               FROM	FAV5_OV_PAYRATE	A				
							WHERE	A.점포코드 = @CD_DEPT
							AND		@YYMM BETWEEN A.적용년월시작 AND A.적용년월종료
							AND		A.등급타입 = @등급타입 

							set @직상점포코드 = @OV점포코드

					    if isnull(@직상점포코드,'') = ''
					    begin			    
							select @직상점포코드 = 직상점포코드 from 점포마스터 where 점포코드 = @CD_DEPT  --'000000286'
							select @CD_DEPT = @직상점포코드
							if @직상점포코드 ='0000000001' 
							   goto findOV				   
			           end
			    
			  end
			  

			  findOV: 
			  begin
			  SELECT  A.일련번호		AS SEQNO
							,		A.점포코드
							,		A.적용년월시작
							,		A.적용년월종료
							,		A.구분
							,		A.등급타입
							,		A.업적구간시작
							,		A.업적구간종료
							,		A.지급율
							
							FROM	FAV5_OV_PAYRATE	A
							
							WHERE	A.점포코드 = @직상점포코드
							AND		@YYMM BETWEEN A.적용년월시작 AND A.적용년월종료
							AND		A.등급타입 LIKE @등급타입 +'%'
			 end
 
		END

		

	END

	/************************************************************************************************************************************************************************************
	   B3.미유지 환수율
	*************************************************************************************************************************************************************************************/
    ELSE If @gbn = 'B3' -- 미유지 환수율
		BEGIN
		SELECT	B3.CD_DEPT
				,	B3.CD_PAYTYPE                         --MetLife GA 사용X
				,	ISNULL(B3.GB_FILTER,'') AS GB_FILTER  --MetLife GA 사용X
				,	B3.KAPPLY_YYMM                        --MetLife GA 사용X
				,	B3.ISRCORPCD
				,	B3.보종코드     	AS BOJONG_CODE   --생보/생저/생종/생연/...
				,	B3.적용년월시작
				,	B3.적용년월종료

				,	B3.RATE01	AS RATE01
				,	B3.RATE02	AS RATE02
				,	B3.RATE03	AS RATE03
				,	B3.RATE04	AS RATE04
				,	B3.RATE05	AS RATE05
				,	B3.RATE06	AS RATE06
				,	B3.RATE07	AS RATE07
				,	B3.RATE08	AS RATE08
				,	B3.RATE09	AS RATE09
				,	B3.RATE10	AS RATE10
				,	B3.RATE11	AS RATE11
				,	B3.RATE12	AS RATE12
				,	B3.RATE13	AS RATE13
				,	B3.RATE14	AS RATE14
				,	B3.RATE15	AS RATE15
				,	B3.RATE16	AS RATE16
				,	B3.RATE17	AS RATE17
				,	B3.RATE18	AS RATE18
				,	B3.RATE19	AS RATE19
				,	B3.RATE20	AS RATE20
				,	B3.RATE21	AS RATE21
				,	B3.RATE22	AS RATE22
				,	B3.RATE23	AS RATE23
				,	B3.RATE24	AS RATE24
				,	B3.RATE25	AS RATE25
				,	B3.RATE26	AS RATE26
				,	B3.RATE27	AS RATE27
				,	B3.RATE28	AS RATE28
				,	B3.RATE29	AS RATE29
				,	B3.RATE30	AS RATE30
				,	B3.RATE31	AS RATE31
				,	B3.RATE32	AS RATE32
				,	B3.RATE33	AS RATE33
				,	B3.RATE34	AS RATE34
				,	B3.RATE35	AS RATE35
				,	B3.RATE36	AS RATE36

			FROM	FAV5_RETURNRATE_TABLE_F30 B3 (NOLOCK)
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@CD_DEPT,@YYMM) S5 ON B3.CD_DEPT = S5.점포코드
			WHERE	@YYMM BETWEEN B3.적용년월시작 AND B3.적용년월종료			
			AND		(CASE WHEN @ISRCORPCD = '' THEN '1' ELSE B3.ISRCORPCD END)
			      = (CASE WHEN @ISRCORPCD = '' THEN '1' ELSE @ISRCORPCD    END)
            ORDER BY B3.ISRCORPCD, B3.적용년월시작, B3.적용년월종료,B3.보종코드
		END
	
	/************************************************************************************************************************************************************************************
	   B4.자동차 지급율
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'B4' -- 자동차 지급율
		BEGIN
				SELECT	B4.CD_DEPT
						,	CASE WHEN B4.CD_DEPT = '0000000001' THEN 'OOGA' ELSE A.점포명 END as 점포명
						,	B4.ISRCORPCD
						,	B4.CD_MULGUN

						,	B4.PAY_RATE1 * 100	AS PAY_RATE1
						,	B4.PAY_RATE2 * 100	AS PAY_RATE2

				FROM	FAV5_CAR_PAY_RATE	B4 --INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) A ON B4.CD_DEPT = A.점포코드
						LEFT OUTER JOIN 점포마스터 A ON B4.CD_DEPT = A.점포코드
				WHERE	B4.CD_DEPT = @CD_DEPT
				AND		B4.ISRCORPCD like @ISRCORPCD+'%'	
					
				--(CASE WHEN @ISRCORPCD7 = '' OR @ISRCORPCD7 ='%' THEN '1' ELSE B4.ISRCORPCD END)
						--=	(CASE WHEN @ISRCORPCD7 = '' OR @ISRCORPCD7 ='%' THEN '1' ELSE @ISRCORPCD7 END)
		END
	
	ELSE IF @gbn = 'B5' -- 자동차 지급율2
	    BEGIN

		  SELECT	B5.CD_DEPT
						,	CASE WHEN B5.CD_DEPT = '0000000001' THEN 'OOGA' ELSE A.점포명 END as 점포명
						,	B5.ISRCORPCD   --  물건코드_IS1012
						,	B5.CD_MULGUN   -- 물건코드상세_IS1013
						,	B5.CD_MULGUN_DTL
						,	B5.PAY_RATE1 * 100							AS PAY_RATE1
						,	B5.PAY_RATE2 * 100							AS PAY_RATE2
						,	(B5.PAY_RATE1 * 100)+(B5.PAY_RATE2 * 100)	AS PAY_ToT
						,	b5.BIGO			

				FROM	FAV5_CAR_PAY_RATE_VER2	B5 -- INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) A ON B5.CD_DEPT = A.점포코드
						LEFT OUTER JOIN 점포마스터 A ON B5.CD_DEPT = A.점포코드
				
				WHERE	B5.CD_DEPT = @CD_DEPT
				AND		B5.ISRCORPCD like @ISRCORPCD+'%'

		END

	/************************************************************************************************************************************************************************************
	   C1.정착지원 대상
	*************************************************************************************************************************************************************************************/


	ELSE IF @gbn = 'C1' -- 정착지원 대상
		BEGIN
				SELECT	C1.NC_CD_DEPT as CD_DEPT	
						,A.점포명
						, C1.NC_NO_EMP as NO_EMP 
						, C1.PAY_YYMM
						, C1.NC_NM_KORNAME
						, C1.CD_PAYTYPE
						, C1.PAY_MONTH
						
				FROM	FAV5_NEWCOMER_PREMIUM	C1 INNER JOIN F_ORG_TopDown(@CD_DEPT) A ON C1.NC_CD_DEPT = A.점포코드
				WHERE	1=1
				AND		C1.NC_NO_EMP LIKE @NO_EMP+'%'					
				ORDER BY C1.NC_NO_EMP		
		END

	/************************************************************************************************************************************************************************************
	   C2.도입양성 대상
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'C2' -- 도입양성 대상 
		BEGIN
			IF @grd = 'M'
				BEGIN
				SELECT	C2.DP_CD_DEPT as CD_DEPT
				,		B.점포명
				,		C2.DP_NO_EMP as NO_EMP
				,		C2.DP_NM_KORNAME
				,		ISNULL(A.직책, 'FP')	AS 직책

				FROM	FAV5_INTRODUCT_MASTER	C2 left outer join 사원마스터V A on C2.DP_NO_EMP = A.사원코드
						INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) B ON A.지점 = B.점포코드
				ORDER BY C2.DP_NO_EMP

				 -- SELECT * FROM FAV5_INTRODUCT_MASTER
				END
			IF	@grd = 'DT' --피도입자 리스트  
				BEGIN
				SELECT	C2.DP_CD_DEPT as CD_DEPT
						,	B.지점명
						,		C2.DP_NO_EMP as NO_EMP
						,		C2.NC_CD_DEPT
						,		C2.NC_NO_EMP
						,		A.사원명
						,		C2.PAY_YYMM
						,		C2.CD_PAYTYPE
						,		C2.PAY_MONTH
				
						,		A.직책
				
				FROM	FAV5_INTRODUCT_PREMIUM	C2 left outer join 사원마스터V A on C2.NC_NO_EMP = A.사원코드
						inner join 점포마스터V B ON C2.NC_CD_DEPT = B.점포코드
				WHERE	1=1
				AND		C2.DP_CD_DEPT = @CD_DEPT
				AND		C2.DP_NO_EMP = @NO_EMP
				ORDER BY C2.DP_NO_EMP, C2.PAY_YYMM
				END
				
		END
	
	/************************************************************************************************************************************************************************************
	   C3.도입/정착 지급율
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'C3' -- 도입/정착 지급율
		BEGIN
			SELECT	C3.CD_DEPT
				,	CASE WHEN C3.CD_DEPT = '0000000001' THEN 'OOGA' ELSE A.점포명 END as 점포명
				,	C3.CD_PAYTYPE

				,	C3.RATE01 * 100		AS RATE01
				,	C3.RATE02 * 100		AS RATE02
				,	C3.RATE03 * 100		AS RATE03
				,	C3.RATE04 * 100		AS RATE04
				,	C3.RATE05 * 100		AS RATE05
				,	C3.RATE06 * 100		AS RATE06
				,	C3.RATE07 * 100		AS RATE07
				,	C3.RATE08 * 100		AS RATE08
				,	C3.RATE09 * 100		AS RATE09
				,	C3.RATE10 * 100		AS RATE10
				,	C3.RATE11 * 100		AS RATE11
				,	C3.RATE12 * 100		AS RATE12

				,	C3.NM_PAYTYPE
				
			FROM	FAV5_INTRO_NEWCOMER_PAY_TABLE	C3 --INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) a ON C3.CD_DEPT = a.점포코드
					LEFT OUTER JOIN 점포마스터		A ON C3.CD_DEPT = a.점포코드
			WHERE	C3.CD_DEPT = @CD_DEPT
			ORDER BY a.순서1, C3.CD_PAYTYPE

			

		END
	
	/************************************************************************************************************************************************************************************
	   D1.보종별 기본타입
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'D1' -- 보종별 기본타입 (20171208 조회조건 수정)
		BEGIN
			SELECT		D1.ACCYYMM, JM.본부명, JM.지사명, JM.지점명 AS 점포명 ,D1.CD_DEPT,D1.본부코드, D1.지사코드 ,D1.지점코드,D1.ISRCORPCD, D1.BOJONG_CODE, D1.CD_PAYTYPE, D1.CD_DIVTYPE
			FROM		FAV5_DEFAULT_PAYTYPE AS D1 
			INNER JOIN SY_HRCODE AS SY 
			on SY.CL_CODE = 'IS22' and D1.BOJONG_CODE = SY.CD_CODE
			left outer JOIN
                F_ORG_TopDown(@CD_DEPT) AS JM 
			ON      D1.CD_DEPT = JM.점포코드
			WHERE		D1.ACCYYMM >= @sdate
			AND			D1.ACCYYMM <= @edate
			AND			D1.ISRCORPCD like @ISRCORPCD+'%'
			AND			D1.CD_DEPT = @CD_DEPT			-- 해당조직만 조회 20171218
			ORDER BY	D1.ACCYYMM, D1.ISRCORPCD, SY.NO_SORT
		END
	
	/************************************************************************************************************************************************************************************
	   D2.일반/일시납/영업월
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'D2' -- 일반/일시납/영업월
		BEGIN
			SELECT		 D2.CD_DEPT
						,a.본부
						,a.본부명
						,a.지사
						,a.지사명
						,a.지점
						,a.지점명
						,a.팀
						,a.팀명
						,D2.보험사코드 
						,D2.GNR_RATE * 100 AS GNR_RATE
						,D2.GNR_RETURN_RATE * 100		AS GNR_RETURN_RATE
						,D2.ONE_RATE * 100				AS ONE_RATE
						,D2.ONE_RETURN_RATE * 100		AS ONE_RETURN_RATE
						,D2.자동차상세구분
						,D2.CAR_RATE * 100				AS CAR_RATE
						,D2.CAR_RETURN_RATE * 100		AS CAR_RETURN_RATE
						,D2.APPLY_DATE
			FROM		FAV5_BRANCH_ETC_CONFIG D2 
			INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) a 
			ON D2.CD_DEPT = a.점포코드
			ORDER BY	D2.APPLY_DATE DESC
		END
	
	/************************************************************************************************************************************************************************************
	   D3.월별 K율
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'D3' -- 월별 K율
		BEGIN
			SELECT	D3.일련번호, D3.점포코드, D3.적용년월시작, D3.적용년월종료, D3.보험사코드, D3.보종코드
			        ,S3.점포명 AS 본부명
					,D3.조정율 * 100		AS 조정율
					,D3.보험사수정율 * 100	AS 보험사수정율
					,'F'				    AS	변경여부
			FROM	FAV5_ISRBOJONG_KRATE D3 (NOLOCK)
					LEFT OUTER JOIN SY_HRCODE	S1 (NOLOCK) ON	S1.CL_CODE = 'IS01' AND D3.보험사코드 = S1.CD_CODE
					LEFT OUTER JOIN SY_HRCODE	S2 (NOLOCK) ON	S2.CL_CODE = 'IS22' AND D3.보종코드 = S2.CD_CODE
					LEFT OUTER JOIN 점포마스터V S3 (NOLOCK) ON  D3.점포코드 = S3.점포코드					
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@CD_DEPT,@YYMM) S5 ON D3.점포코드 = S5.점포코드
			WHERE	@YYMM BETWEEN D3.적용년월시작 AND D3.적용년월종료
			AND		(CASE WHEN @ISRCORPCD = '' THEN '1' ELSE D3.보험사코드 END)
			      = (CASE WHEN @ISRCORPCD = '' THEN '1' ELSE @ISRCORPCD    END)
			ORDER BY D3.보험사코드, S1.NO_SORT, S2.NO_SORT, S3.점포코드
		END
	
	/************************************************************************************************************************************************************************************
	   D4.명세문구
	*************************************************************************************************************************************************************************************/
		
	ELSE IF @gbn = 'D4' -- 명세문구
		BEGIN
			SELECT	D4.ACCYYMM
			,		D4.CD_DEPT
			,		a.점포명
			,		D4.SENTENCE

			FROM	FAV5_REPORT_SENTENCE	D4  INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) a ON D4.CD_DEPT = a.점포코드
												--LEFT OUTER JOIN 점포마스터V B ON D4.CD_DEPT = B.점포코드
			ORDER BY D4.ACCYYMM DESC
		END
	
	/************************************************************************************************************************************************************************************
	   D5.통장표시내용
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'D5' -- 통장표시내용
		BEGIN
			SELECT	D5.ACCYYMM
			,		D5.CD_DEPT
			,		CASE WHEN D5.CD_DEPT = '0000000001' THEN 'OOGA' ELSE a.점포명 END as 점포명
			,		D5.RECEIVER_MEMO

			FROM	FAV5_BANKBOOK_MEMO	D5 --INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT) a ON D5.CD_DEPT = a.점포코드
					LEFT OUTER JOIN 점포마스터V A ON D5.CD_DEPT = A.점포코드
			WHERE	D5.CD_DEPT = @CD_DEPT
		END
	
	/************************************************************************************************************************************************************************************
	   E1.(지사) 모집/유지 지급율
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'E1'	-- (지사) 모집/유지 지급율
		BEGIN
			--모집/유지 커미션 지급율
			SELECT	FA.CD_DEPT
			,		FA.CD_PAYTYPE
			,		ISNULL(FA.GB_FILTER, '')	AS GB_FILTER
			,		FA.NM_PAYTYPE
			
			,		FA.KAPPLY_YYMM				AS KAPPLY_YYMM
			,		FA.A_RATE * 100				AS A_RATE
			,		FA.RATE01 * 100				AS RATE01
			,		FA.RATE01_SUNGGA * 100		AS RATE01_SUNGGA
			,		FA.RATE01_PREPAY * 100		AS RATE01_PREPAY
			
			,		FA.RATE02 * 100		AS RATE02
			,		FA.RATE03 * 100		AS RATE03
			,		FA.RATE04 * 100		AS RATE04
			,		FA.RATE05 * 100		AS RATE05
			,		FA.RATE06 * 100		AS RATE06
			,		FA.RATE07 * 100		AS RATE07
			,		FA.RATE08 * 100		AS RATE08
			,		FA.RATE09 * 100		AS RATE09
			,		FA.RATE10 * 100		AS RATE10
			,		FA.RATE11 * 100		AS RATE11
			,		FA.RATE12 * 100		AS RATE12
			,		FA.RATE13 * 100		AS RATE13
			,		FA.RATE14 * 100		AS RATE14
			,		FA.RATE15 * 100		AS RATE15
			,		FA.RATE16 * 100		AS RATE16
			,		FA.RATE17 * 100		AS RATE17
			,		FA.RATE18 * 100		AS RATE18
			,		FA.RATE19 * 100		AS RATE19
			,		FA.RATE20 * 100		AS RATE20
			,		FA.RATE21 * 100		AS RATE21
			,		FA.RATE22 * 100		AS RATE22
			,		FA.RATE23 * 100		AS RATE23
			,		FA.RATE24 * 100		AS RATE24
			,		FA.RATE25 * 100		AS RATE25
			,		FA.RATE26 * 100		AS RATE26
			,		FA.RATE27 * 100		AS RATE27
			,		FA.RATE28 * 100		AS RATE28
			,		FA.RATE29 * 100		AS RATE29
			,		FA.RATE30 * 100		AS RATE30
			,		FA.RATE31 * 100		AS RATE31
			,		FA.RATE32 * 100		AS RATE32
			,		FA.RATE33 * 100		AS RATE33
			,		FA.RATE34 * 100		AS RATE34
			,		FA.RATE35 * 100		AS RATE35
			,		FA.RATE36 * 100		AS RATE36
			
			,		RATE_TOTAL	=	FA.RATE01 * 100
								+	FA.RATE01_SUNGGA * 100
								+	FA.RATE01_PREPAY * 100
								+	FA.RATE02 * 100
								+	FA.RATE03 * 100
								+	FA.RATE04 * 100
								+	FA.RATE05 * 100
								+	FA.RATE06 * 100
								+	FA.RATE07 * 100
								+	FA.RATE08 * 100
								+	FA.RATE09 * 100
								+	FA.RATE10 * 100
								+	FA.RATE11 * 100
								+	FA.RATE12 * 100
								+	FA.RATE13 * 100
								+	FA.RATE14 * 100
								+	FA.RATE15 * 100
								+	FA.RATE16 * 100
								+	FA.RATE17 * 100
								+	FA.RATE18 * 100
								+	FA.RATE19 * 100
								+	FA.RATE20 * 100
								+	FA.RATE21 * 100
								+	FA.RATE22 * 100
								+	FA.RATE23 * 100
								+	FA.RATE24 * 100
								+	FA.RATE25 * 100
								+	FA.RATE26 * 100
								+	FA.RATE27 * 100
								+	FA.RATE28 * 100
								+	FA.RATE29 * 100
								+	FA.RATE30 * 100
								+	FA.RATE31 * 100
								+	FA.RATE32 * 100
								+	FA.RATE33 * 100
								+	FA.RATE34 * 100
								+	FA.RATE35 * 100
								+	FA.RATE36 * 100

			FROM	FAV4_PAYRATE_TABLE_F01			FA
			WHERE	FA.CD_DEPT = @CD_DEPT
			AND		NM_PAYTYPE LIKE '%' + @NM_PAYTYPE + '%'
			;
		END

	/************************************************************************************************************************************************************************************
	   E2.(지사) 계약무효 환수율
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'E2'	-- (지사) 계약무효 환수율
		BEGIN
			--계약무효 환수율
			SELECT	FA.CD_DEPT
			,		FA.CD_PAYTYPE
			,		ISNULL(FA.GB_FILTER, '')	AS GB_FILTER
			
			,		FA.RATE01 * 100	AS RATE01
			,		FA.RATE02 * 100	AS RATE02
			,		FA.RATE03 * 100	AS RATE03
			,		FA.RATE04 * 100	AS RATE04
			,		FA.RATE05 * 100	AS RATE05
			,		FA.RATE06 * 100	AS RATE06
			,		FA.RATE07 * 100	AS RATE07
			,		FA.RATE08 * 100	AS RATE08
			,		FA.RATE09 * 100	AS RATE09
			,		FA.RATE10 * 100	AS RATE10
			,		FA.RATE11 * 100	AS RATE11
			,		FA.RATE12 * 100	AS RATE12
			,		FA.RATE13 * 100	AS RATE13
			,		FA.RATE14 * 100	AS RATE14
			,		FA.RATE15 * 100	AS RATE15
			,		FA.RATE16 * 100	AS RATE16
			,		FA.RATE17 * 100	AS RATE17
			,		FA.RATE18 * 100	AS RATE18
			,		FA.RATE19 * 100	AS RATE19
			,		FA.RATE20 * 100	AS RATE20
			,		FA.RATE21 * 100	AS RATE21
			,		FA.RATE22 * 100	AS RATE22
			,		FA.RATE23 * 100	AS RATE23
			,		FA.RATE24 * 100	AS RATE24
			,		FA.RATE25 * 100	AS RATE25
			,		FA.RATE26 * 100	AS RATE26
			,		FA.RATE27 * 100	AS RATE27
			,		FA.RATE28 * 100	AS RATE28
			,		FA.RATE29 * 100	AS RATE29
			,		FA.RATE30 * 100	AS RATE30
			,		FA.RATE31 * 100	AS RATE31
			,		FA.RATE32 * 100	AS RATE32
			,		FA.RATE33 * 100	AS RATE33
			,		FA.RATE34 * 100	AS RATE34
			,		FA.RATE35 * 100	AS RATE35
			,		FA.RATE36 * 100	AS RATE36

			FROM	FAV4_RETURNRATE_TABLE_F30 FA
			WHERE	FA.CD_DEPT = @CD_DEPT
			;
		END

	/************************************************************************************************************************************************************************************
	  IS893. 표준활동 조건 
	*************************************************************************************************************************************************************************************/
	ELSE IF @gbn = 'IS893'	-- (지사) 계약무효 환수율
	BEGIN
		SELECT	SA.점포코드		AS CD_DEPT
		,		CD.점포명	 	  
		,		SA.항목코드		AS CD_MULGUN
		,		SA.조건1
		,		SA.조건2
		,		SA.비고
 
		,		SA.수정사원코드
		,		SA.수정일자


		FROM	FAV5_STANDARD_ACTIVITY						SA
				INNER JOIN F_ORG_TopDown_현시점(@CD_DEPT)	CD ON SA.점포코드 = CD.점포코드
	END

	/************************************************************************************************************************************************************************************
	   OR. 팀장OR 조회
	*************************************************************************************************************************************************************************************/

	ELSE IF @gbn = 'OR' -- 팀장OR 조회
		BEGIN
			
			SELECT b.본부명, b.지사명, b.지점명, b.팀명, a.사원코드, b.사원명,a.시작년월, a.종료년월, a.SEQ, a.팀장코드, d.사원명 as 팀장명, a.비고, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자
			FROM   FAV5_팀장OR a (NOLOCK)
				inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and LEFT(@YYMM,6) between b.시작년월 and b.종료년월
				left outer join 사원마스터V d (nolock) on a.팀장코드 = d.사원코드
				inner join F_ORG_TopDown(@CD_DEPT) c on b.직상점포코드 = c.점포코드
			order by d.사원명, b.본부명, b.지사명, b.지점명, b.팀명

		END
	
END



