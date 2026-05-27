/*
 수수료 출금조회랑 연계된, 지사 미수금조회

-- P_PayWithdrawMisu_지사미수금조회 'd','201609','0000000286','001'

PAY_점포미수금관리
 관리항목이, 수수료환수일 경우 --------
 총수수료 => (+)수수료
 당월공제대상 => (-)수수료
 당월공제 => 환수수수료
 1. 총수수료에 (+)수수료 계산하여 들어가게
 2. 당월공제대상에 (-)수수료 계산하여 들어가게
 3. 당월공제 : 실제 환수된 수수료 ( 출금에 환수수수료 항목, 수기등록된거반영)

 --------------------------
*/ 
CREATE proc [dbo].[P_PayWithdrawMisu_지사미수금조회]
@구분        varchar(1) = 'm',
@업적년월    varchar(6) ='201609',
@점포코드    varchar(10) = '0000000286',
@관리항목    varchar(10)=''
as
  set nocount on;

 if @구분 = 's' begin  -- summary

  select a.업적년월, b.본부명,b.지사명,b.지점명,a.점포코드,  
         sum(총수수료) 총수수료,sum(전월이월) 전월이월,
         sum(당월공제대상) 당월공제대상,sum(당월공제) 당월공제,sum(당월미공제) 당월미공제,
		 max(b.순서3) 순서3
		 into #tmp_Rst  -- drop table #tmp_Rst
		 from PAY_점포미수금관리 a
			  inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) b on a.점포코드 = b.점포코드 
			  inner join SY_HRCODE c on a.관리항목 = c.cd_code  and c.cl_code='SY53' 
	 where a.업적년월 = @업적년월 
	 group by a.업적년월, b.본부명,b.지사명,b.지점명,a.점포코드
	
	select * from #tmp_Rst order by 순서3
	 
 end


 if @구분 = 'm'  -- master

	 select a.업적년월, b.본부명,b.지사명,b.지점명,a.점포코드, c.cd_code 관리항목코드,c.nm_code 관리항목,총수수료,전월이월,당월공제대상,당월공제,당월미공제,적요 from PAY_점포미수금관리 a
			  inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) b on a.점포코드 = b.점포코드 
			  inner join SY_HRCODE c on a.관리항목 = c.cd_code  and c.cl_code='SY53' 
	 where a.업적년월 = @업적년월
	 order by c.cd_code

 if @구분 = 'd' -- detail

	 select a.업적년월,b.본부명,b.지사명,b.지점명,c.cd_code,c.nm_code 관리항목,총수수료,전월이월,당월공제대상,당월공제,당월미공제,적요 from PAY_점포미수금관리 a
			  inner join 점포마스터_현시점V b on a.점포코드 = b.점포코드 
			  inner join SY_HRCODE c on a.관리항목 = c.cd_code  and c.cl_code='SY53' 
	 where a.점포코드 = @점포코드
	   and a.관리항목 = @관리항목
	 order by a.업적년월 desc, c.cd_code
