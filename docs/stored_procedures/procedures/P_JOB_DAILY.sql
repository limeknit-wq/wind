
CREATE proc [dbo].[P_JOB_DAILY]

AS

SET NOCOUNT ON;

 declare @weekday  varchar(1) 
 	 ,   @ACCYYMM	NVARCHAR(6)
	 ,	 @CURDATE	NVARCHAR(8)
	 ,	 @ACCDAY	NVARCHAR(2)
	 ,	 @P1_ACCYYMM	NVARCHAR(6)
	 ,	 @P2_ACCYYMM	NVARCHAR(6)
	 ,	 @P3_ACCYYMM	NVARCHAR(6)
	 ,	 @ISRCORPCD	NVARCHAR(10)  
	 ,	 @CURYEAR	NVARCHAR(4)  
 
--오늘날짜
SET @CURDATE = CONVERT(NVARCHAR(8), GETDATE(), 112);
  
SET @P1_ACCYYMM = CONVERT(NVARCHAR(6), DATEADD(mm, -1, GETDATE()), 112);
SET @P2_ACCYYMM = CONVERT(NVARCHAR(6), GETDATE(), 112);
SET @P3_ACCYYMM = CONVERT(NVARCHAR(6), DATEADD(mm, 1, GETDATE()), 112);

--현재년도
SET @CURYEAR = CONVERT(NVARCHAR(4), GETDATE(), 112);
 

  select @weekday =   datepart(WEEKDAY,convert(varchar(10),getdate(),120)) 
  --  1:일요일 2:월요일,3,4:수요일,5:목, 6:금,7:토 
 ----------------------------------------------------------------
   

  ---------------------------------------------------------------------------------------------------------------------
 -- 1. 사원 재정보증처리,,, 현재일자 기준...   Daily
   UPDATE a
      SET 보험계약상태 = '02'  -- 말소..
	  -- select *
     FROM 사원_재정보증 as a
    WHERE a.계약종료일 < @CURDATE
	
	exec P_SY_JOB_이력관리 '사원_재정보증', 'Daily', '사원재정보증 말소 처리','E','처리완료'
 --------------------------------------------------------------------------------------------------------------------- 
    
   -- 2. 계약업로드 자료 자동 삭제...Daily
	      -- 3개월자료 까지만 가지고 있게..., 계약업로드 임시 테이블..
	  if right(@CURDATE,2) in ('01','02','03')  -- 매월초 한번 삭제...
	  begin
	     delete from 계약_장기보유계약업로드 where left(작업일자,6) <=  convert(varchar(6), dateadd(M,-3,getdate()),112)
		 delete from 계약_수금업로드 where left(수금반영일자,6) <=  convert(varchar(6), dateadd(M,-3,getdate()),112)

		 -- index rebuild
		 ALTER INDEX ALL ON dbo.계약_장기보유계약업로드 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		 UPDATE STATISTICS 계약_장기보유계약업로드
		 ALTER INDEX ALL ON dbo.계약_수금업로드 REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90)  
		 UPDATE STATISTICS 계약_수금업로드

		 exec P_SY_JOB_이력관리 '업로드삭제_계약.수금', 'Monthly', '3개월이전업로드삭제','E','처리완료'
	  end
   ----------------------------------------------------------------------------------

   -- 3.유지율 생성 , 전월자료 => 당월 5, 15 일에 생성... Monthly
  if (right(@CURDATE,2) in ('05',  '15') ) begin

      exec P_계약_유지율_00_생성  @P1_ACCYYMM
	  exec P_SY_JOB_이력관리 '유지율생성', 'Monthly', '매월15일_전월자료생성','E','처리완료'
	  
      exec P_계약_유지율_00_고액계약_생성   @P1_ACCYYMM
	  exec P_SY_JOB_이력관리 '유지율생성(고액계약)', 'Monthly', '매월15일_전월자료생성(고액계약)','E','처리완료'
	  

	 -- select * from SY_JOB_이력관리 where 프로시저명 ='유지율생성' order by 처리시간 desc

  end
   

   -- 4. 본사관리계약과, 사업단관리계약 매칭 처리.
    --   1:일요일 2:월요일,3,4:수요일,5:목, 6:금,7:토
   if @weekday in ('6','3')  -- 금(6), 화(3) 새벽에 돌린다.
   begin
      exec P_계약매칭_본사_사업단계약
   end
   	   

	-- 5. 후보자,  3개월이전 미처리건 삭제처리건,,,  아직 실행은 하지 말것... ---------------------------
	if (right(@CURDATE,2) in ('01') ) begin --매월 1일 실행.. 이민희과장님 요청
	   -- drop table #tmp_삭제대상자
		create table #tmp_삭제대상자(
		    사원코드   varchar(10),
		    계약유무   varchar(1) default 'N',
		    사용인유무 varchar(1) default 'N',
            수수료지급여부 varchar(1) default 'N' -- 2021-08-11 추가
		)

		insert into #tmp_삭제대상자
		select 사원코드, 'N' 계약유무, 'N' 사용인유무, 'N' 수수료지급여부
		 from 사원_후보자_영업사원 a 
		 where 사업단_진행상태 = '01'  -- 신청건
		  and 신청일자 < convert(varchar(8), dateadd(m,-3,getdate()),112) -- 3개월이전자료.
	 
		 insert into #tmp_삭제대상자
		  select 사원코드, 'N' 계약유무, 'N' 사용인유무, 'N' 수수료지급여부
		 from 사원_후보자_임직원 a 
		 where 진행상태 = '01'  -- 본사승인, 03:반려
		  and 신청일자 < convert(varchar(8), dateadd(m,-3,getdate()),112) -- 3개월이전자료.
	   
		  -- 계약체크
		  update a set 계약유무 ='Y'
			from #tmp_삭제대상자 a
		   inner join 계약마스터 b on a.사원코드 = b.모집사원코드

		  -- 사용인코드 체크 
		  update a set 사용인유무 ='Y'
			from #tmp_삭제대상자 a
		   inner join 사원_사용인코드 b on a.사원코드 = b.사원코드

        -- 수수료데이터 체크,2021-08-11 추가
          update a
          set    수수료지급여부 ='Y'
          from   #tmp_삭제대상자 a
          inner join
                 수수료집계_사원 b (nolock)
          on     a.사원코드 = b.사원코드

          -- 수수료데이터 체크, 메가리치확인, 2021-08-11 추가
          update a
          set    수수료지급여부 ='Y'
          from   #tmp_삭제대상자 a
          inner join
                 수수료집계_사원_메가리치 b (nolock)
          on     a.사원코드 = b.사원코드
          where  a.수수료지급여부 <> 'Y'

         -- 2022-03-16 추가, 수수료 지급대상자 일경우 삭제 안되게
		 /* update a
          set    수수료지급여부 ='Y'
          from   #tmp_삭제대상자 a
          inner join
                 SY_마감_사원마스터 b (nolock)
          on     a.사원코드 = b.사원코드  
		  */
		  -- 삭제대상자.-----------drop table #삭제사원---------------------------
		   select 사원코드 
			into #삭제사원
			from #tmp_삭제대상자 where (계약유무 ='N' and 사용인유무 = 'N' and 수수료지급여부 = 'N')

		  -- 삭제처리
		--   select * from #삭제사원 a 
		--	   inner join 사원마스터 b on a.사원코드 = b.사원코드 
		--	select * from #삭제사원 a 
		--	   inner join 사원점포변경이력 b on a.사원코드 = b.사원코드  
		--	select * from #삭제사원 a 
		--	   inner join 사원_사용인코드 b on a.사원코드 = b.사원코드
		--	select * from #삭제사원 a 
		--	   inner join 사원_상세1 b on a.사원코드 = b.사원코드 
		--	select * from #삭제사원 a 
		--	   inner join 사원_상세2 b on a.사원코드 = b.사원코드 x
		
			delete a
			from 사원_후보자_영업사원 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 
			delete a
			from 사원_후보자_임직원 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 
			delete a
			from 사원마스터 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 

			delete a
			from 사원점포변경이력 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 
			delete a
			from 사원_직급변경이력 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 
			delete a
			from 사원_상세1 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 
			delete a
			from 사원_상세2 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 
			delete a
			from sy_sysuser a
			inner join #삭제사원 b on a.NO_EMP = b.사원코드 
			delete a
			from 사원_계좌정보 a
			inner join #삭제사원 b on a.사원코드 = b.사원코드 
		end

	 -----------------------------------------------------------------------------------------

  -- 6. 월말월초집중계약 생성 , 전월자료 => 당월 15 ... Monthly
  if (right(@CURDATE,2) in ('15') ) begin
     
	  exec P_리스크_월말월초집중계약_생성 @P1_ACCYYMM,'admin'
	  exec P_리스크_모집자수금자상이_생성 @P1_ACCYYMM,'admin'
	  exec P_리스크_계약다건설계사_생성 'i', @P1_ACCYYMM,'admin'
	  exec P_리스크_자기계약_생성 @P1_ACCYYMM, 'admin' 
      
  end

  -- 마감아이디 자동 생성
  if (right(@CURDATE,2) in ('01','02','03') ) begin
     if not exists(select 'x' from SY_마감_관리마스터 where 업적년월 = @P1_ACCYYMM) 
	 begin
      insert into SY_마감_관리마스터( 업적년월, 인사마감,조직마감,  비고,등록사원코드)		
	  select @P1_ACCYYMM, 'N', 'N', @P1_ACCYYMM+' -> 마감아이디 자동생성','ADMIN'

	  declare @마감아이디 int
	  set @마감아이디 = SCOPE_IDENTITY()
	  select @마감아이디 

	  if (@마감아이디 is not null) begin
	     if not exists(select 'x' from SY_마감_상세항목 where 마감아이디 = @마감아이디 ) 
	        insert into SY_마감_상세항목( 마감아이디, 업적년월, 마감항목, 등록사원코드)
	        select @마감아이디,@P1_ACCYYMM, CD_CODE, 'ADMIN' from SY_HRCODE a where CL_CODE = 'SY64' and YN_USE='T' and CD_CODE <> '*'
      end  
	 end
  end

  -- 99. 토,일 인덱스 리빌드 & update statics 작업실행
  if @weekday in (1,7) begin  -- 일요일, 토요일
      exec P_Job_index_리빌드 'A'  -- 인사관련테이블   1주차 일요일
	  exec P_Job_index_리빌드 'B'  -- 계약관련테이블   3주차 토요일
	  exec P_Job_index_리빌드 'C'  -- 수수료관련테이블 3주차 일요일
  end

