



-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-03-21
-- Description: JointWork 조회

-- exec P_JointWorkSearch_상세조회 '0000000591','201907',''
-- exec P_JointWorkSearch_상세조회 '0000000001','201906',''

--select * from 사원마스터v where 사원명 = '전선일' -- 001099
--
--select * from 사원마스터v where 사원명 = '장현수' -- 001099
--select * from 사원마스터v where 사원명 = '이상명' -- 001189
--select * from 사원마스터v where 사원명 = '진호천' -- 001264
--select * from 사원마스터v where 사원명 = '양동옥' -- 000903
--
-- ==================================================
CREATE PROCEDURE [dbo].[P_JointWorkSearch_상세조회]
@점포코드		 VARCHAR(10) 
,@조회년월		 VARCHAR(6) 
,@멘토사번		 VARCHAR(10) 


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
		--상세 조회(지점별 최근 4개월 jw 데이터 조회)
		BEGIN	
			declare
				@조회년월카운트 VARCHAR(10) = ''
				,@4개월전신청년월 VARCHAR(6) = ''
				,@LoopCnt		 INT		  = 0
				,@STRSQL		 VARCHAR(MAX) = ''		--원본 테이블에 jw구분별 임시컬럼4개 생성용
				,@STRSQL2		 VARCHAR(MAX) = ''		--조회년월(기준)의 최근 4개월로서 각 월별 임시테이블 생성용
				,@STRSQL3		 VARCHAR(MAX) = ''		--최종 결과 (최종임시테이블 출력용)
				,@STRSQL_UPDATE	 VARCHAR(MAX) = ''		--@STRSQL 에서 만든 임시컬럼 4개에 각각 멘토가 승인처리(결과:02)한 count수(jw구분수)를 update 처리용
				;
		
			IF ISNULL(@멘토사번,'') != ''	--엑셀(전체)이 아닌 기본 조회시
			BEGIN
				set @4개월전신청년월 = LEFT(convert(varchar(8),dateadd(MM, -3 , @조회년월+'01'),112),6)
	
				--2. 임시테이블 컬럼생성
				set @STRSQL =				' SELECT	hu.지점, hu.지점명, hu.사원코드 AS 멘토사번, hu.사원명 as 멘토명, HU2.사원코드 as 멘티사원코드, hu2.사원명 as 멘티사원명, hu2.위촉차월수'
				WHILE (@LoopCnt <= 3)	--LoopCnt(0~3) : 4개월 count
				BEGIN	
					set @조회년월카운트 = LEFT(convert(varchar(8),dateadd(MM, -@LoopCnt , @조회년월+'01'),112),6)	--조회년월 기준 최근4개월 조회년월 Date 값
		
					--J/W1, J/W2, R/P, S/P 항목의 임시컬럼 생성
					set @STRSQL = @STRSQL + '		,CONVERT(int, 0) AS 신청년월_JW1_' + CONVERT(VARCHAR,@LoopCnt)
					set @STRSQL = @STRSQL +	'		,CONVERT(int, 0) AS 신청년월_JW2_' + CONVERT(VARCHAR,@LoopCnt)
					set @STRSQL = @STRSQL +	'		,CONVERT(int, 0) AS 신청년월_RP_'  + CONVERT(VARCHAR,@LoopCnt)
					set @STRSQL = @STRSQL +	'		,CONVERT(int, 0) AS 신청년월_SP_'  + CONVERT(VARCHAR,@LoopCnt)

					--JW구분별로 결과가 승인처리인 것을 COUNT 하여 JW구분수로 추출
					--조회년월카운트별 임시테이블 4개(최근 4개월) 생성
					set @STRSQL2 = @STRSQL2 + ' SELECT  멘토사번,hu2.사원명 as 멘토명,멘티사원코드,hu.사원명 as 멘티사원명,LEFT(신청일자,6) AS 신청월,jw구분,count(*) AS jw구분수	'
					set @STRSQL2 = @STRSQL2	+ ' 		,ROW_NUMBER() OVER(PARTITION BY 멘티사원코드,jw구분 ORDER BY 멘티사원코드) AS ROWNUM										'  
					set @STRSQL2 = @STRSQL2	+ ' INTO	#사원_JointWork_임시_'+@조회년월카운트+''
					set @STRSQL2 = @STRSQL2	+ ' FROM	사원_JointWork a																											'  
					set @STRSQL2 = @STRSQL2	+ ' INNER JOIN 사원마스터v hu on a.멘티사원코드 = hu.사원코드							 	'	--hu.사원명  == Mentee 사원명 의미
					set @STRSQL2 = @STRSQL2	+ ' LEFT OUTER JOIN 사원마스터v hu2 on a.멘토사번 = hu2.사원코드							'	--hu2.사원명 == Mentor 사원명 의미
					set @STRSQL2 = @STRSQL2	+ ' where	LEFT(a.jw일자,6) = '''+ @조회년월카운트+'''																					'
					set @STRSQL2 = @STRSQL2	+ ' and		ISNULL(hu2.사원코드,'''') = '''+@멘토사번+'''																							  '
					set @STRSQL2 = @STRSQL2	+ ' and		결과 = ''02''							  '		-- 결과가 승인인 경우를 COUNT
					set @STRSQL2 = @STRSQL2	+ ' GROUP BY a.멘토사번, hu2.사원명, a.멘티사원코드, hu.사원명, jw구분, LEFT(a.신청일자,6)	 	'

					--위 @STRSQL2에서 추출한 #사원_JointWork_임시_@조회년월카운트의 JW구분수를 위 @STRSQL 에서 생성한 임시컬럼(신청년월_JW1_@LoopCnt)에 Update 처리
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' UPDATE	a'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' SET		 신청년월_JW1_' + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''01'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' 		,신청년월_JW2_' + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''02'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' 		,신청년월_RP_'  + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''03'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' 		,신청년월_SP_'  + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''04'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' FROM	#사원_JointWork AS a'

					SET @LoopCnt = @LoopCnt +1;	--전월로 이동
				END

				--위 임시컬럼에 jw구분수 데이터로 update 처리한 데이터를 최종 결과추출할 임시테이블(#사원_JointWork)로 생성
				set @STRSQL = @STRSQL	+' INTO	#사원_JointWork'
										+' FROM	사원마스터v hu'
										+' LEFT OUTER JOIN 사원_JointWork a  on a.멘티사원코드 = hu.사원코드 '
										+' INNER JOIN F_ORG_TopDown('''+@점포코드+''') gr on hu.직상점포코드 = gr.점포코드'		--조직별
										+' LEFT OUTER JOIN SY_HRCODE b1 on a.jw구분 = b1.cd_code and b1.cl_code = ''HU238'''	--JointWork 구분(HU238)		, 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
										+' LEFT OUTER JOIN SY_HRCODE b2 on a.결과 = b2.cd_code and b2.cl_code = ''HU239'''		--JointWork 결과처리(HU239)	, 01:신청중, 02:완료, 03:반려
										+' LEFT OUTER JOIN 사원마스터v hu2 on HU.사원코드 = hu2.Mentor사번'						--hu2.사원명 == Mentor 사원명 의미
										+' LEFT OUTER JOIN 사원마스터v hu3 on HU.사원코드 = hu3.MP사번'							--hu3.사원명 == MP 사원명 의미
										+' where	hu2.재직여부 = ''재직'' and hu2.권한코드 = ''00025'''	--hu2 는 멘티, hu는 멘토
										+'   and	ISNULL(hu2.Mentor사번,'''') = '''+@멘토사번+''''	--선택한 Mentor 의 Mentee가 jw신청 데이터를 찾기 위함.
										+' GROUP BY hu.지점, hu.지점명, hu.사원코드, hu.사원명, HU2.사원코드, hu2.사원명, hu2.위촉차월수'-- a.신청일자



				-- 3.결과	
				set @STRSQL3 =' select 지점, 지점명, 멘토사번, 멘토명, 멘티사원코드, 멘티사원명, 위촉차월수 '
							+' , 신청년월_JW1_0, 신청년월_JW2_0, 신청년월_RP_0, 신청년월_SP_0, (신청년월_JW1_0 + 신청년월_JW2_0 + 신청년월_RP_0 + 신청년월_SP_0) AS 신청년월_0_SUM '
							+' , 신청년월_JW1_1, 신청년월_JW2_1, 신청년월_RP_1, 신청년월_SP_1, (신청년월_JW1_1 + 신청년월_JW2_1 + 신청년월_RP_1 + 신청년월_SP_1) AS 신청년월_1_SUM '
							+' , 신청년월_JW1_2, 신청년월_JW2_2, 신청년월_RP_2, 신청년월_SP_2, (신청년월_JW1_2 + 신청년월_JW2_2 + 신청년월_RP_2 + 신청년월_SP_2) AS 신청년월_2_SUM '
							+' , 신청년월_JW1_3, 신청년월_JW2_3, 신청년월_RP_3, 신청년월_SP_3, (신청년월_JW1_3 + 신청년월_JW2_3 + 신청년월_RP_3 + 신청년월_SP_3) AS 신청년월_3_SUM '
							+' from #사원_JointWork '
				--print @STRSQL2
				--print @STRSQL
				--print @STRSQL_UPDATE
				--print @STRSQL3
				exec(@STRSQL2 + @STRSQL + @STRSQL_UPDATE + @STRSQL3)
			END

			ELSE IF ISNULL(@멘토사번,'') = ''	--엑셀(전체)시
			BEGIN
				set @4개월전신청년월 = LEFT(convert(varchar(8),dateadd(MM, -3 , @조회년월+'01'),112),6)
	
				--2. 임시테이블 컬럼생성
				set @STRSQL =				' SELECT	hu.지점, hu.지점명, hu.사원코드 AS 멘토사번, hu.사원명 as 멘토명, HU2.사원코드 as 멘티사원코드, hu2.사원명 as 멘티사원명, hu2.위촉차월수'
				WHILE (@LoopCnt <= 3)	--LoopCnt(0~3) : 4개월 count
				BEGIN	
					set @조회년월카운트 = LEFT(convert(varchar(8),dateadd(MM, -@LoopCnt , @조회년월+'01'),112),6)	--조회년월 기준 최근4개월 조회년월 Date 값
		
					--J/W1, J/W2, R/P, S/P 항목의 임시컬럼 생성
					set @STRSQL = @STRSQL + '		,CONVERT(int, 0) AS 신청년월_JW1_' + CONVERT(VARCHAR,@LoopCnt)
					set @STRSQL = @STRSQL +	'		,CONVERT(int, 0) AS 신청년월_JW2_' + CONVERT(VARCHAR,@LoopCnt)
					set @STRSQL = @STRSQL +	'		,CONVERT(int, 0) AS 신청년월_RP_'  + CONVERT(VARCHAR,@LoopCnt)
					set @STRSQL = @STRSQL +	'		,CONVERT(int, 0) AS 신청년월_SP_'  + CONVERT(VARCHAR,@LoopCnt)

					--JW구분별로 결과가 승인처리인 것을 COUNT 하여 JW구분수로 추출
					--조회년월카운트별 임시테이블 4개(최근 4개월) 생성
					set @STRSQL2 = @STRSQL2 + ' SELECT  멘토사번,hu2.사원명 as 멘토명,멘티사원코드,hu.사원명 as 멘티사원명,LEFT(신청일자,6) AS 신청월,jw구분,count(*) AS jw구분수	'
					set @STRSQL2 = @STRSQL2	+ ' 		,ROW_NUMBER() OVER(PARTITION BY 멘티사원코드,jw구분 ORDER BY 멘티사원코드) AS ROWNUM										'  
					set @STRSQL2 = @STRSQL2	+ ' INTO	#사원_JointWork_임시_'+@조회년월카운트+''
					set @STRSQL2 = @STRSQL2	+ ' FROM	사원_JointWork a																											'  
					set @STRSQL2 = @STRSQL2	+ ' INNER JOIN 사원마스터v hu on a.멘티사원코드 = hu.사원코드							 	'	--hu.사원명  == Mentee 사원명 의미
					set @STRSQL2 = @STRSQL2	+ ' LEFT OUTER JOIN 사원마스터v hu2 on a.멘토사번 = hu2.사원코드							'	--hu2.사원명 == Mentor 사원명 의미
					set @STRSQL2 = @STRSQL2	+ ' where	LEFT(a.jw일자,6) = '''+ @조회년월카운트+'''																					'
					set @STRSQL2 = @STRSQL2	+ ' and		결과 = ''02''							  '		-- 결과가 승인인 경우를 COUNT
					set @STRSQL2 = @STRSQL2	+ ' GROUP BY a.멘토사번, hu2.사원명, a.멘티사원코드, hu.사원명, jw구분, LEFT(a.신청일자,6)	 	'

					--위 @STRSQL2에서 추출한 #사원_JointWork_임시_@조회년월카운트의 JW구분수를 위 @STRSQL 에서 생성한 임시컬럼(신청년월_JW1_@LoopCnt)에 Update 처리
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' UPDATE	a'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' SET		 신청년월_JW1_' + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''01'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' 		,신청년월_JW2_' + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''02'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' 		,신청년월_RP_'  + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''03'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' 		,신청년월_SP_'  + CONVERT(VARCHAR,@LoopCnt) +' = isnull((SELECT jw구분수 FROM #사원_JointWork_임시_' + @조회년월카운트 + ' WHERE 멘토사번 = A.멘토사번 AND 멘티사원코드 = A.멘티사원코드 AND jw구분 = ''04'' AND ROWNUM = 1),0)'
					set @STRSQL_UPDATE = @STRSQL_UPDATE + ' FROM	#사원_JointWork AS a'

					SET @LoopCnt = @LoopCnt +1;	--전월로 이동
				END

				--위 임시컬럼에 jw구분수 데이터로 update 처리한 데이터를 최종 결과추출할 임시테이블(#사원_JointWork)로 생성
				set @STRSQL = @STRSQL	+' INTO	#사원_JointWork'
										+' FROM	사원마스터v hu'
										+' LEFT OUTER JOIN 사원_JointWork a  on a.멘티사원코드 = hu.사원코드 '
										+' INNER JOIN F_ORG_TopDown('''+@점포코드+''') gr on hu.직상점포코드 = gr.점포코드'		--조직별
										+' LEFT OUTER JOIN SY_HRCODE b1 on a.jw구분 = b1.cd_code and b1.cl_code = ''HU238'''	--JointWork 구분(HU238)		, 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
										+' LEFT OUTER JOIN SY_HRCODE b2 on a.결과 = b2.cd_code and b2.cl_code = ''HU239'''		--JointWork 결과처리(HU239)	, 01:신청중, 02:완료, 03:반려
										+' LEFT OUTER JOIN 사원마스터v hu2 on HU.사원코드 = hu2.Mentor사번'						--hu2.사원명 == Mentor 사원명 의미
										+' LEFT OUTER JOIN 사원마스터v hu3 on HU.사원코드 = hu3.MP사번'							--hu3.사원명 == MP 사원명 의미
										+' where	hu2.재직여부 = ''재직'' and hu2.권한코드 = ''00025'''	--hu2 는 멘티, hu는 멘토
										+' GROUP BY hu.지점, hu.지점명, hu.사원코드, hu.사원명, HU2.사원코드, hu2.사원명, hu2.위촉차월수'-- a.신청일자



				-- 3.결과	
				set @STRSQL3 =' select 지점, 지점명, 멘토사번, 멘토명, 멘티사원코드, 멘티사원명, 위촉차월수 '
							+', 신청년월_JW1_0, 신청년월_JW2_0, 신청년월_RP_0, 신청년월_SP_0, (신청년월_JW1_0 + 신청년월_JW2_0 + 신청년월_RP_0 + 신청년월_SP_0) AS 신청년월_0_SUM '
							+', 신청년월_JW1_1, 신청년월_JW2_1, 신청년월_RP_1, 신청년월_SP_1, (신청년월_JW1_1 + 신청년월_JW2_1 + 신청년월_RP_1 + 신청년월_SP_1) AS 신청년월_1_SUM '
							+', 신청년월_JW1_2, 신청년월_JW2_2, 신청년월_RP_2, 신청년월_SP_2, (신청년월_JW1_2 + 신청년월_JW2_2 + 신청년월_RP_2 + 신청년월_SP_2) AS 신청년월_2_SUM '
							+', 신청년월_JW1_3, 신청년월_JW2_3, 신청년월_RP_3, 신청년월_SP_3, (신청년월_JW1_3 + 신청년월_JW2_3 + 신청년월_RP_3 + 신청년월_SP_3) AS 신청년월_3_SUM '
							+' from #사원_JointWork '
				exec(@STRSQL2 + @STRSQL + @STRSQL_UPDATE + @STRSQL3)
			END

		END ----상세 조회(지점별 최근 4개월 jw 데이터 조회) ------------------//끝

	
    --P_JointWorkSearch_상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


