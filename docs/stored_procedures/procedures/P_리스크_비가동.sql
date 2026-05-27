/*
  비가동자 추출
  3개월, 6개월
  ic,Kim 
  2020.01.28

  P_리스크_비가동 'i','202007','admin'
*/
CREATE proc [dbo].[P_리스크_비가동]
@구분          varchar(1) = 'i',
@기준년월      varchar(6) = '201912',
@작업사원코드  varchar(10) = 'admin'
as

  set nocount on;

  declare @시작년월_6개월 varchar(6),
          @시작년월_3개월 varchar(6),
		  @해촉기준일자 varchar(8),
		  @ADMIN여부	varchar(2)
	
	
	set @해촉기준일자 =   convert(varchar(6), dateadd(month,1,@기준년월+'01'),112)+'01'

    -- 2024.08.29 추가 : 본사_전체 권한 추가
	if (select 권한코드 from 사원마스터V where 사원코드=@작업사원코드) IN ('00005', '00001') BEGIN
		SET @ADMIN여부 = 'Y'
	END
	ELSE SET @ADMIN여부 = 'N'
 --- 프로시져

 if @구분 = 'i' begin

	IF EXISTS (
		select 'x' 
		from 리스크_비가동
		where 기준년월 = @기준년월
	)  BEGIN
		
		IF @ADMIN여부 = 'N' BEGIN
			RAISERROR('해당 기준년월에 이미 추출된 데이터가 있습니다. 담당자에게 문의하세요.', 16,1)
			RETURN;
		END

		IF @ADMIN여부 = 'Y' BEGIN
			delete 리스크_비가동 where 기준년월 = @기준년월
		END
	END
  

    if not exists( select 'x' from Pay_증권번호별수수료 where 업적년월 = @기준년월 ) begin
	        RAISERROR('해당 기준년월 (수입)수수료 반영 작업전 입니다. (20일 이후에 추출하세요)', 16,1)
			RETURN;
	end

 -- 202007, M214639

  -- select * from 사원마스터_시점별V where 사원코드 = 'M811325'   --'M214639'

/*
  이사님 비가동자 산출 관련하여 검수결과 대상자 조정이 필요하여 요청드립니다.

대상자를 사원구분 '영업사원'으로 한정하여 주시고 아래 코드는 사원구분 값을 삭제해 주세요

M211770	1사업단
M211771	2사업단
M211772	3사업단 

  select   update a set 사원구분= '' from 사원마스터 a where 사원코드 ='M211772'
*/


  -- 최근 6개월 가동체크
  insert into 리스크_비가동(관련사원코드,기준년월, 비가동_3개월,비가동_6개월, 진행상태,  등록사원코드)     
   select distinct hu.사원코드, @기준년월, 'Y','Y', '01', 'admin'
  from 사원마스터_시점별V hu(nolock) 
  --inner join F_ORG_TopDown_과거시점조직연동('0000000000',@기준년월) OG on hu.직상점포코드 = OG.점포코드 
 where @기준년월 between LEFT(hu.시작년월,6) and LEFT(hu.종료년월 ,6)
   and (isnull(hu.퇴직일자,'') = '' or hu.퇴직일자 >= @해촉기준일자 )
   AND LEFT(hu.입사일자,6) NOT BETWEEN CONVERT(VARCHAR(6),DATEADD(Month, -2, CONVERT(DATE,@기준년월+'01')),112) AND @기준년월
   and 사원구분 = '001'  -- 영업사원만..
   and 재직구분 = '001'  -- 위촉자만.
   and 입사일자 < @해촉기준일자
  
                                                                                                                                                                                                                                                                                                       
  -- select distinct 사원코드,  @기준년월,'Y','Y', '01', 'admin'  from F_재적기준('0000000000',@기준년월) a where 가동재적여부 ='Y'
  -- 비가동 = 'Y' , 가동 = 'N'
  /*
  select a.관련사원코드, b.업적년월 가동년월, count(*) 건수
    into #tmp_6개월가동
    from 리스크_비가동 a
	 inner join 수수료상세_사원 b (nolock) on b.수수료명 like '초회수수료%'  
	                                          and b.업적년월  between   convert(varchar(6),dateadd(m,-5,@기준년월+'01'),112) and @기준년월  
											  and b.사원코드 = a.관련사원코드  
											  and b.사원코드 = b.수금사원코드 
											  and b.수수료구분 = 'FC'
											  and b.지급액 > 0
    group by a.관련사원코드, b.업적년월 
 */
	
    select a.관련사원코드, b.업적년월 가동년월, count(*) 건수
      into #tmp_6개월가동
      from 리스크_비가동 a
	 inner join Pay_증권번호별수수료 b (nolock) on b.업적년월  between  convert(varchar(6),dateadd(m,-5,@기준년월+'01'),112) and @기준년월  
											   and b.사원코드 = a.관련사원코드  
											   and left(b.계약일자,6) = b.업적년월 
											   -- and b.초회수수료 = 0
	where a.기준년월 = @기준년월 
    group by a.관련사원코드, b.업적년월 


      -- select 업적년월, 사원코드, 수수료명, 회차, 상품종류, 수수료구분명,지급액
    --from 수수료상세_사원 where 업적년월 = '202007' and 수수료명 = '초회수수료'  and 지급액 > 0

     --inner join 계약마스터 b on a.관련사원코드 = b.모집사원코드 and 계약일자 between convert(varchar(8),dateadd(m,-5,@기준년월+'01'),112) and @기준년월+'31' 
	 --                                and b.계약상태 not in ('C02','C04') -- C02:청약철회,C04:반송
 
    select *
	  into #tmp_3개월가동
	 from #tmp_6개월가동 
	 where 가동년월 between convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112) and @기준년월 
 
/*
USE [mega2014]
GO
CREATE NONCLUSTERED INDEX [<Name of Missing Index, sysname,>]
ON [dbo].[수수료상세_사원] ([업적년월],[수수료명],[지급액])
INCLUDE ([사원코드])
GO
*/

/*
  select a.관련사원코드, left(계약일자,6) 가동년월, count(*) 건수
    into #tmp_3개월가동
    from 리스크_비가동 a
     inner join 계약마스터 b on a.관련사원코드 = b.모집사원코드 and 계약일자 between  convert(varchar(8),dateadd(m,-2,@기준년월+'01'),112) and @기준년월+'31' 
	                                 and b.계약상태 not in ('C02','C04') -- C02:청약철회,C04:반송
  group by a.관련사원코드, left(계약일자,6)
  */

  -- select * from #tmp_6개월가동 

  -- 6개월  가동여부 체크
   update a set 비가동_6개월 ='N'  -- N:가동, Y:비가동
     from 리스크_비가동 a
     inner join #tmp_6개월가동 b on a.관련사원코드 = b.관련사원코드 
	where a.기준년월 = @기준년월

	--  3개월 가동여부 체크
   update a set 비가동_3개월 ='N'  -- N:가동, Y:비가동
     from 리스크_비가동 a
     inner join #tmp_3개월가동 b on a.관련사원코드 = b.관련사원코드 
	where a.기준년월 = @기준년월


	-- 당월건수
	update a set 
	     가동건수_당월 = b.건수
	 from 리스크_비가동 a
	   inner join #tmp_6개월가동 b on a.관련사원코드 = b.관련사원코드 
	                                  and 가동년월 = @기준년월
	where a.기준년월 = @기준년월
	-- M-1
	update a set 
	     가동건수_M1 = b.건수
	 from 리스크_비가동 a
	   inner join #tmp_6개월가동 b on a.관련사원코드 = b.관련사원코드 
	                                  and 가동년월 = convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112)
	where a.기준년월 = @기준년월
	-- M-2
	update a set 
	     가동건수_M2 = b.건수
	 from 리스크_비가동 a
	   inner join #tmp_6개월가동 b on a.관련사원코드 = b.관련사원코드 
	                                  and 가동년월 = convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112)
	where a.기준년월 = @기준년월
	-- M-3
	update a set 
	     가동건수_M3 = b.건수
	 from 리스크_비가동 a
	   inner join #tmp_6개월가동 b on a.관련사원코드 = b.관련사원코드 
	                                  and 가동년월 = convert(varchar(6),dateadd(m,-3,@기준년월+'01'),112)
	where a.기준년월 = @기준년월
	-- M-4
	update a set 
	     가동건수_M4 = b.건수
	 from 리스크_비가동 a
	   inner join #tmp_6개월가동 b on a.관련사원코드 = b.관련사원코드 
	                                  and 가동년월 = convert(varchar(6),dateadd(m,-4,@기준년월+'01'),112)
	where a.기준년월 = @기준년월
	-- M-5
	update a set 
	     가동건수_M5 = b.건수
	 from 리스크_비가동 a
	   inner join #tmp_6개월가동 b on a.관련사원코드 = b.관련사원코드 
	                                  and 가동년월 = convert(varchar(6),dateadd(m,-5,@기준년월+'01'),112)
	where a.기준년월 = @기준년월

	-- 가동은 삭제한다...
	delete from 리스크_비가동 where 기준년월 =  @기준년월 and 비가동_3개월 = 'N'

	delete from 리스크_비가동 where 기준년월 =  @기준년월 and 관련사원코드 in ( select 사원코드 from 사원마스터 where 사원명 = '기능테스트')  -- 기능테스트 자 삭제...
	   

 end	 