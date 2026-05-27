/*
  DESC : job or batch 작업 처리 이력.,
  2019.04.03
  IC,Kim

*/
create proc P_SY_JOB_이력관리
@프로시져명       varchar(50) ='',
@처리빈도         varchar(10) = '',
@처리내용         varchar(100)='',
@처리구분         varchar(1) = '',
@처리메시지       varchar(100) = ''
as
 set nocount on;

   insert into SY_JOB_이력관리(프로시저명, 처리빈도, 처리내용, 처리구분, 처리시간, 처리메시지)
   select @프로시져명,@처리빈도,@처리내용,@처리구분,getdate(),@처리메시지
