
 CREATE proc P_ContractKeepPer_확정최종산출년월
  @구분  varchar(1)=''
 as
 set nocount on;

 declare @MSG  varchar(200) ,
         @MaxOutDate varchar(6)


		  select @MaxOutDate = max(산출년월) 
		    from 계약_유지율_보험사항목별 where  보험사코드 = 'ISR112' and 유지율구분 like '%확정%'

		  set @MSG = ' 매트라이프 확정 유지율이 최종 반영된 산출월은 [ '+left(@MaxOutDate,4)+'-'+right(@MaxOutDate,2) +' ] 입니다.  매월 20일 이후에 전월자료 반영됩니다.'

		  select @MSG as MSG