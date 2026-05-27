
/***************************************************************
-- 작성일	:	2017.08.21
-- 작성자	:	B.S.H
-- 설명		:	P_FPInComeCalcDataPgm_건별생성_환산_통합


-- 참고사항	: 
      --1.사용화면 : FPInComeCalcDataPgm (FP수수료 정산자료(본사))
	  --2.본부코드 : 전체 집계 없음.(본부별 / 보험사별 집계해야 함)

	  --3.지급타입 및 K성적 설정
	     --CSLIFE(0000000008) 본부 전체 : 환산보험료 * K율 = K성적
	     --직영파트(0000000006) /지점채널(0000000016) 만 적용 : 초년도환산보험료 * K율 = K성적

-- 순서
-- 1.환산기초 생성 PROC : EXEC P_FPInComeCalcDataPgm_건별생성_환산_통합 '201704', '0000000001','ISR103', '자료생성','전체','ADMIN'
-- 2.지급타입 연결 PROC : EXEC P_FPInComeCalcDataPgm_건별생성_환산_통합 '201704', '0000000001','ISR103', '지급타입','전체','ADMIN'
-- 3.정산성적계산  PROC : EXEC P_FPInComeCalcDataPgm_건별생성_환산_통합 '201704', '0000000001','ISR103', '정산성적','전체','ADMIN'

-- EXEC P_FPInComeCalcDataPgm_건별생성_환산_통합 '201711','0000000017','ISR000','자료생성','ADMIN'
-- Drop Proc P_FPInComeCalcDataPgm_건별생성_환산_통합

 EXEC P_FPInComeCalcDataPgm_건별생성_환산_통합 '201711','0000000017','ISR101','자료생성',0,36,'ADMIN'
***************************************************************/

CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_건별생성_환산_통합]
  @업적년월        VARCHAR(6),
  @점포코드	       VARCHAR(10),  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)/직영-지점2채널(0000001465)... (※본부(0000000001)전체 집계 없음)
  @보험사코드	   VARCHAR(10),  
  @작업구분        VARCHAR(10),  --자료생성/자료삭세/지급타입/정산성적/수수료계산/확정
  @시작회차		 VARCHAR(8)  = '',
  @종료회차		 VARCHAR(8)  = '',
--  @작업상세        VARCHAR(10),  --전체/성적(환산성적)/환산(환산기초)
  @작업자	       VARCHAR(10)	
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE 
  @보험사명	  AS VARCHAR(50)   = '',
  @SP명       AS VARCHAR(200)  = '',
  @SQL01      AS VARCHAR(3000) = '',
  @항목코드	  AS VARCHAR(10)

BEGIN

--※본부코드 : 전체 집계 없음.(본부별 / 보험사별 집계해야 함)
--IF @본부코드 = '전체'  SET @본부코드 = '0000000001';  --0000000001:한국보험금융(주)
 
/***********************************************************************************
                         임시테이블 생성 (시작)
 ***********************************************************************************/
CREATE TABLE #지급타입(
 본부코드   VARCHAR(10), 
 지급타입   VARCHAR(50), 
 보험사코드 VARCHAR(10), 
 보종코드   VARCHAR(50), 
 K율        NUMERIC(10,5) DEFAULT 0, 
 시작년월   VARCHAR(8), 
 종료년월   VARCHAR(8) 
)

CREATE TABLE #보험사코드(
 항목코드       VARCHAR(10)
)
/***********************************************************************************
                         임시테이블 생성 (끝)
 ***********************************************************************************/

	--마감여부 체크
/*	
	IF @업적년월 <= '201604'
    BEGIN
		RAISERROR('수수료 집계가 마감되어 계산할 수 없습니다...',16, 1, '', '', '')
		RETURN
	END
*/	
   -------------------------------------- ERROR CHECK (START) ---------------------------------
   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

   IF EXISTS( SELECT '1' 
			 FROM PAY_증권번호별_환산기초 A
				 inner join F_ORG_TopDown(@점포코드) B on A.직상점포코드 = B.점포코드
			 WHERE A.업적년월 = @업적년월 
			 AND A.마감여부 = 'Y')
	begin
			Raiserror('해당 점포는 이미 마감되었습니다.',16, 1, '', '', '')
			return
	end

	--	09061007	150410002
   -- 임머시기 XXX
   if @작업자 <> 'ADMIN'
   begin
		declare @n본부			varchar(10) = ''
		,		@n지사			varchar(10) = ''
		,		@n본부_등록사원 varchar(10) = ''
		,		@n지사_등록사원 varchar(10) = ''
		
		select @n본부 = 본부
		, @n지사 = isnull(지사,'')
		from 점포마스터V (nolock)
		where 점포코드 = @점포코드
		

		select @n본부_등록사원 = 본부, @n지사_등록사원 = isnull(지사,'')
		from 사원마스터_시점별V (nolock)
		where @업적년월 between 시작년월 and 종료년월
		and 사원코드 = @작업자

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end
   -------------------------------------- ERROR CHECK (END) ---------------------------------

	CREATE TABLE #계약마스터(
		보험사코드	VARCHAR(10)
		, 증권번호	VARCHAR(50)
		, 보종코드	VARCHAR(10)
		, 계약일자  VARCHAR(20)
		, 상품명	VARCHAR(100)
		, 원보험료  NUMERIC(18,0)
		, 납입주기  VARCHAR(10)
		, 계약상태명 VARCHAR(20)
	)

	IF @보험사코드 = 'ISR000'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE (nolock)
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L','N')
			AND YN_USE = 'T'

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명)
			SELECT 보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명
			FROM 계약마스터V (nolock)

		  END
	  ELSE IF @보험사코드 = 'ISR100'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L')
			AND YN_USE = 'T'

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명)
			SELECT 보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명
			FROM 계약마스터V (nolock)
			WHERE LEFT(보험사코드, 4) = 'ISR1'
		  END
	  ELSE IF @보험사코드 = 'ISR200'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('N')
			AND YN_USE = 'T'

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명)
			SELECT 보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명
			FROM 계약마스터V (nolock)
			WHERE LEFT(보험사코드, 4) = 'ISR2'
		  END
	  ELSE
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT @보험사코드 AS 항목코드

			INSERT INTO #계약마스터(보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명)
			SELECT 보험사코드, 증권번호, 보종코드,계약일자,상품명,원보험료,납입주기,계약상태명
			FROM 계약마스터V (nolock)
			WHERE 보험사코드 = @보험사코드
		  END

	UPDATE A
	SET 증권번호 = REPLACE(증권번호, '-','')
	FROM #계약마스터 A

	select 보험사코드, 증권번호, 보종코드, 계약일자, 상품명, 원보험료,납입주기,계약상태명
	into #계약마스터2
	from #계약마스터

	--2. 증권번호 앞 '0' 제거
	WHILE 1=1 
	BEGIN
		UPDATE A 
		SET A.증권번호 = SUBSTRING(A.증권번호, 2, 50)
		FROM #계약마스터2 A
		WHERE 증권번호 LIKE '0%'
    
		IF @@ROWCOUNT = 0  BREAK;
	END

	delete a
	from #계약마스터2 a
	inner join #계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호

	DECLARE AA CURSOR FOR  
	
	  SELECT 항목코드
	  FROM #보험사코드
	      
	OPEN AA;

	FETCH NEXT FROM AA INTO  @항목코드
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

		   --보험사코드, 보험사명 설정
		   ---------------------------------------------------------------------//START
		   SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) from SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @항목코드)
		   ---------------------------------------------------------------------//END


			--1-1.보험사별 환산 건별생성
			IF (@작업구분 = '자료생성')
			BEGIN
				 --SET @작업상세 = '환산';

				/*******************************************************************************************
						1.KOINSNET GA : 직영지점/CS-LIFE 조직은 환산방식으로 지급수수료 계산함. (시작)
				  -- 해당 SP에서는 원장별 추출함(월초성적 및 건별 추출함)
				 *******************************************************************************************/  


				 SET @SP명 = 'P_FPInComeCalcDataPgm_'+ @보험사명 + '_건별생성_환산';

				 IF EXISTS(SELECT 'X' FROM sysobjects WHERE type = 'P' and name = @SP명)
				 BEGIN
					  --신 PROC : EXEC P_FPInComeCalcDataPgm_교보생명_건별생성_환산 업적년월, 본부코드, 보험사코드,작업상세,작업자
					  SET @SQL01 = 'EXEC P_FPInComeCalcDataPgm_'
									+ @보험사명 
									+ '_건별생성_환산'
									+ ' ''' + @업적년월   +''' '
									+', ''' + @점포코드   +''' '
									+', ''' + @항목코드 +''' '
									+', ''' + @시작회차 +''' '
									+', ''' + @종료회차 +''' '
									+', ''' + @작업자     +''' ';
	          
					  --PRINT(@SQL01);
					  EXEC(@SQL01);		 
				 END
				 ELSE
				 BEGIN
					RAISERROR('해당 보험사는 현재 작업중입니다...',16, 1, '', '', '')
					RETURN
				 END
				/*******************************************************************************************
						1.KOINSNET GA : 직영지점/CS-LIFE 조직은 환산방식으로 지급수수료 계산함. (끝)
				 *******************************************************************************************/  

				/*******************************************************************************************
									  2.지급타입/ 납입방법 매칭작업 (시작)
				 *******************************************************************************************/  

				 --계약상태에 따른 계약상태명 설정
				 UPDATE A 
					SET 계약상태명 = ISNULL(B.NM_CODE,'')
				   FROM Pay_증권번호별_환산기초 AS A
						INNER JOIN SY_HRCODE AS B (NOLOCK)  ON B.CL_CODE = 'IS74' AND A.계약상태 = B.CD_CODE
						--※선택한 조직으로
					   inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					   inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				 WHERE A.계약상태 <> ''
				 AND	A.보험사코드 = @항목코드 
				 AND	A.업적년월   = @업적년월
				 ;
 
				 --2.납입방법 설정
				 UPDATE A 
					SET 납입방법 = ISNULL(B.계약상태,'')
				   FROM Pay_증권번호별_환산기초 AS A
						INNER JOIN 계약_계약상태값관리 AS B (NOLOCK)  ON B.보험사코드 = @항목코드 AND A.보험사납입방법 = B.원수사계약상태 AND B.구분 = '납방'
						--※선택한 조직으로
        			    inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					    inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				 WHERE	isnull(A.보험사납입방법,'') <> ''
				 AND	A.보험사코드 = @항목코드 
				 AND	A.업적년월   = @업적년월


				--1.[FAV5_CONTRACT_PAYTYPE] 보험사+증권번호별 이력테이블에서 지급타입 매칭
				--UPDATE AA 
				--   SET AA.지급타입 = ISNULL(BB.CD_PAYTYPE,'') 
				--  FROM Pay_증권번호별_환산기초 AA
				--       INNER JOIN FAV5_CONTRACT_PAYTYPE BB (NOLOCK) ON AA.증권번호 = BB.CONTACTNO AND AA.보험사코드 = BB.ISRCORPCD AND ISNULL(BB.CD_PAYTYPE,'') <> ''
				--       --※선택한 조직으로
				--	   INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CC ON AA.직상점포코드 = CC.점포코드
				--  WHERE AA.보험사코드 = @항목코드 
				--    AND AA.업적년월   = @업적년월	
				--	AND ISNULL(AA.지급타입,'') = ''
				--;
        
				--2.납입방법 설정(납입방법 = '' 인 경우 보유계약 참조)
				UPDATE AA
				   SET AA.납입방법 = ISNULL(BB.납입주기,'')
				  FROM Pay_증권번호별_환산기초 AA
					   INNER JOIN #계약마스터 BB (NOLOCK) ON AA.증권번호 = BB.증권번호 AND BB.보험사코드 = @항목코드
					--※선택한 조직으로
        			   inner join 사원마스터_시점별V c (nolock) on aa.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					   inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				  WHERE AA.보험사코드 = @항목코드 
					AND AA.업적년월   = @업적년월	
					AND ISNULL(AA.보험사납입방법,'') = ''
				;

				UPDATE AA
				   SET AA.납입방법 = ISNULL(BB.납입주기,'')
				  FROM Pay_증권번호별_환산기초 AA
					   INNER JOIN #계약마스터2 BB (NOLOCK) ON AA.증권번호 = BB.증권번호 AND BB.보험사코드 = @항목코드
					--※선택한 조직으로
        			   inner join 사원마스터_시점별V c (nolock) on aa.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					   inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				  WHERE AA.보험사코드 = @항목코드 
					AND AA.업적년월   = @업적년월	
					AND ISNULL(AA.보험사납입방법,'') = ''
				;
				
				--#####################################################
				-- FAV5_CONTRACT_PAYTYPE 에 없는 건 추가 (시작)
				--#####################################################
				SELECT A.보험사코드, A.증권번호
				INTO #신규_CONTRACT_PAYTYPE
				FROM Pay_증권번호별_환산기초 A (NOLOCK)
					left outer join FAV5_CONTRACT_PAYTYPE B (NOLOCK) on A.증권번호 = B.CONTACTNO AND A.보험사코드 = B.ISRCORPCD
					inner join F_ORG_TopDown(@점포코드) d on A.직상점포코드 = d.점포코드
				WHERE A.보험사코드 = @항목코드 
				AND A.업적년월   = @업적년월
				AND B.CONTACTNO IS NULL
				GROUP BY A.보험사코드, A.증권번호

				INSERT INTO FAV5_CONTRACT_PAYTYPE (ISRCORPCD,CONTACTNO,CD_PAYTYPE,YN_ACCOUNT,NO_REGIST,DT_REGIST)
				SELECT 보험사코드, 증권번호, '','T','ADMIN',getdate()
				FROM #신규_CONTRACT_PAYTYPE

				DROP TABLE #신규_CONTRACT_PAYTYPE
				--#####################################################
				-- FAV5_CONTRACT_PAYTYPE 에 없는 건 추가 (끝)
				--#####################################################

				/*******************************************************************************************
									  2.지급타입/ 납입방법 매칭작업 (끝)
				 *******************************************************************************************/  
				
				--###########################################
				-- 도래회차 설정
				update a
				set a.계약일자 = replace(a.계약일자,'-','')
				from Pay_증권번호별_환산기초 a
					--※선택한 조직으로
        			   inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					   inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				where a.보험사코드 = @항목코드
				and a.업적년월 = @업적년월

				update AA
				set AA.도래회차 = CASE WHEN ISDATE(AA.계약일자) = 1 
									  THEN datediff(mm,AA.계약일자,@업적년월+'01') + 1
									  ELSE CASE WHEN ISDATE(AA.계약일자+'01') = 1 
												THEN datediff(mm,AA.계약일자+'01',@업적년월+'01') + 1
												ELSE 0
												END
									  END
				from Pay_증권번호별_환산기초 AA
					--※선택한 조직으로
        			   inner join 사원마스터_시점별V c (nolock) on aa.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					   inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				WHERE AA.보험사코드 = @항목코드 
				AND AA.업적년월   = @업적년월


				update A
				set A.원도래회차 = datediff(mm,B.계약일자,@업적년월+'01') + 1
				,	A.원계약일자 = B.계약일자								 
				from Pay_증권번호별_환산기초 A
					inner join #계약마스터 B on A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 and ISDATE(B.계약일자) = 1 
				WHERE A.보험사코드 = @항목코드 
				AND A.업적년월   = @업적년월

				update A
				set A.원도래회차 = datediff(mm,B.계약일자,@업적년월+'01') + 1
				,	A.원계약일자 = B.계약일자								 
				from Pay_증권번호별_환산기초 A
					inner join #계약마스터2 B on A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 and ISDATE(B.계약일자) = 1
					--※선택한 조직으로
        			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				WHERE A.보험사코드 = @항목코드 
				AND A.업적년월   = @업적년월

				--보유계약 보종코드로 업데이트, 보유계약 계약상태 추가
				update AA
				set AA.보종코드 = b.보종코드
				,	AA.보유계약상태 = isnull(b.계약상태명,'')
				from Pay_증권번호별_환산기초 AA
					inner join #계약마스터 (nolock) b on AA.증권번호 = b.증권번호 and AA.보험사코드 = b.보험사코드
					--※선택한 조직으로
        			inner join 사원마스터_시점별V c (nolock) on aa.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				WHERE AA.보험사코드 = @항목코드 
				AND AA.업적년월   = @업적년월

				update AA
				set AA.보종코드 = b.보종코드
				,	AA.보유계약상태 = isnull(b.계약상태명,'')
				from Pay_증권번호별_환산기초 AA
					inner join #계약마스터2 (nolock) b on AA.증권번호 = b.증권번호 and AA.보험사코드 = b.보험사코드
					--※선택한 조직으로
        			inner join 사원마스터_시점별V c (nolock) on aa.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				WHERE AA.보험사코드 = @항목코드 
				AND AA.업적년월   = @업적년월

				UPDATE AA
				SET AA.정산대상여부 = CASE AA.보유계약상태 WHEN '반송' THEN 'N'
													 WHEN '청약철회' THEN 'N'
													 ELSE 'Y'
													 END
				FROM Pay_증권번호별_환산기초 AA
					inner join F_ORG_TopDown(@점포코드) d on AA.직상점포코드 = d.점포코드
				WHERE AA.보험사코드 = @항목코드 
				AND AA.업적년월   = @업적년월
				AND AA.정산대상여부 = 'Y'

				-- 보종마스터 상품명으로 보종 업데이트
				update	a
				set		보종코드		= p2.보종코드
				from	Pay_증권번호별_환산기초 as a

						left outer join 상품보종마스터 as p2 (nolock)
						on a.보험사코드 = p2.보험사코드
						and REPLACE(REPLACE(RTRIM(LTRIM(p2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
						--※선택한 조직으로
        				inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					    inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				where	a.보험사코드	= @항목코드
				and     isnull(p2.보종코드,'') <> ''
				and		p2.보종코드 <> '없음'
				and		isnull(a.보종코드,'') <> isnull(p2.보종코드,'')
				AND		a.업적년월   = @업적년월

				-- 환수, 감액, 무효해지 음수처리
				update a
				set 환산보험료 = case when isnull(환산보험료,0) <> 0 
										then -1 * abs(환산보험료)
										else 환산보험료
										end
				,	초년도환산보험료 = case when isnull(초년도환산보험료,0) <> 0 
										then -1 * abs(초년도환산보험료)
										else 초년도환산보험료
										end
				from Pay_증권번호별_환산기초 a
						--※선택한 조직으로
        				inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					    inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				where 업적년월 = @업적년월
				and 보험사코드 = @항목코드
				and 계약상태 IN ('C08', 'C15', 'C10')

			END

			--1-2.보험사별 환산성적(정산성적)
			ELSE IF (@작업구분 = '정산성적')
			BEGIN
				 --KOINSNET GA : 직영지점/CS-LIFE 조직은 환산방식으로 지급수수료 계산함.
				 -- 해당 SP에서는 원장별 추출함(정산성적계산)
				 ----------------------------------------------------------------------------------------------------//시작
				 EXEC P_FPInComeCalcDataPgm_정산성적계산 @업적년월,@점포코드,@항목코드,@작업자;
				 ----------------------------------------------------------------------------------------------------//끝
			END
			--2.보험사별 환산 건별삭제
			ELSE IF (@작업구분 = '자료삭제')
			BEGIN
				 --KOINSNET GA : 직영지점/CS-LIFE 조직은 환산방식으로 지급수수료 계산함.
				 -- 해당 SP에서는 원장별 추출함(월초성적 및 건별 추출함)
				 -----------------------------------------------------------------------------------------------------------------------//시작
				 --1.환산기준 지급수수료 기초자료
				 DELETE A
				  FROM Pay_증권번호별_환산기초 A
					   --※선택한 조직으로
        			   inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
					   inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
				  WHERE A.보험사코드 = @항목코드 
					AND A.업적년월   = @업적년월
				  ;
				 -----------------------------------------------------------------------------------------------------------------------//끝
			END
	
			--3.보험사별 환산 지급타입생성
			ELSE IF @작업구분 = '지급타입'
			BEGIN
				 -----------------------------------------------------------------------------------------------------------------------//시작
				 --1.지급타입 매칭 : FAV5_CONTRACT_PAYTYPE(칼럼:CD_PAYTYPE)/Pay_증권번호별_환산기초(칼럼:지급타입) 매칭작업
				 EXEC P_FPInComeCalcDataPgm_지급타입연결 @업적년월,@점포코드,@항목코드,@작업자;
				 -----------------------------------------------------------------------------------------------------------------------//끝
			END
	

			/*
			--4.보험사별 지급수수료 계산(코인스직영, CS라이프파트 : 본부별 작업)
			ELSE IF (@작업구분 = '수수료계산')
			BEGIN
				 --1.보험사별 지급수수료 계산(코인스직영, CS라이프파트)
				 -----------------------------------------------------------------------------------------------------------------------//시작
				 IF @본부코드 = '0000000008' --CS라이프파트
					BEGIN
						 EXEC P_InComeContractPgm_지급수수료_CSLIFE @업적년월, @항목코드,@작업자;
					END
				 ELSE    --코인스 직영
					BEGIN
						 EXEC P_InComeContractPgm_지급수수료_코인스 @업적년월, @항목코드,@작업자;
					END
				 -----------------------------------------------------------------------------------------------------------------------//끝
			END
			*/

			/*
			--확정 (확정 테이블 이관처리 : 본부별 작업)
			ELSE IF (@작업구분 = '확정')
			BEGIN
				 --1.확정 테이블 삭제
				 -----------------------------------------------------------------------------------------------------------------------//시작		 
				 --1.환산기준 지급수수료 기초자료
				 DELETE FROM Pay_증권번호별_환산기초_확정 WHERE 보험사코드 = @항목코드 AND 본부코드 = @본부코드 AND 업적년월 = @업적년월;

				 --2.환산성적 기초자료
				 DELETE FROM Pay_증권번호별_환산성적_확정 WHERE 보험사코드 = @항목코드 AND 본부코드 = @본부코드 AND 업적년월 = @업적년월;
				 -----------------------------------------------------------------------------------------------------------------------//끝

				 --2.확정 테이블 자료 이관
				 -----------------------------------------------------------------------------------------------------------------------//시작		 
				 --1.환산기준 지급수수료 기초자료
				 SELECT *
				 FROM   Pay_증권번호별_환산기초_확정 
				 WHERE  보험사코드 = @항목코드 AND 본부코드 = @본부코드 AND 업적년월 = @업적년월;

				 --2.환산성적 기초자료
				 SELECT *
				 FROM   Pay_증권번호별_환산성적_확정 
				 WHERE  보험사코드 = @항목코드 AND 본부코드 = @본부코드 AND 업적년월 = @업적년월;
				 -----------------------------------------------------------------------------------------------------------------------//끝
			END
			*/

		FETCH NEXT FROM AA INTO @항목코드

	END
	     
	CLOSE AA;
	DEALLOCATE AA;

	DROP TABLE #계약마스터;
	DROP TABLE #계약마스터2;

END



