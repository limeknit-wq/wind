
/*
  -- 일일작업
  -- 수금마스터의 최종입금일, 최종월도를 계약마스터에 반영
*/
create proc [dbo].[P_SY_일일작업_계약에수금반영]
as
 -- 최종입금일, 최종월도 
 -- select * from 계약마스터 where 증권번호 ='20095330414'

set nocount on;

 create table #tmp_최종수금(
   보험사코드      varchar(10),
   증권번호        varchar(30),
   최종월도        varchar(6),
   최종입금일      varchar(8)
 )
 
 -- 수금마스터에 최종입금일, 최종월도 
 insert into #tmp_최종수금
 select 보험사코드,증권번호,max(최종월도) 최종월도, max(최종입금일) 최종입금일
   from 계약_수금마스터 
  where 보험사코드 is not null   -- = 'ISR201' 
    and 증권번호   is not null   --  = '20095330414' 
	and 수금상태   = 'IS01'
 group by 보험사코드, 증권번호 

 CREATE NONCLUSTERED INDEX idx_tmp_01 on #tmp_최종수금(보험사코드,증권번호);

 -- 최종 수금상태 반영... 
  update a 
     set 최종납입월도 = b.최종월도, 최종납입일 = b.최종입금일
   from 계약마스터 a
   inner join #tmp_최종수금 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
 -- where a.증권번호  ='20095330414'

