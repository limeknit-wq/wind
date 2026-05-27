 /*
   점포 폐쇄시 적용
   작성일 : 2016.04.22
   작성자 : IC,KIM
 */
 CREATE proc [dbo].[P_OrgCmpPgm_점포폐쇄적용]
  @점포코드  nvarchar(10)='',
  @폐쇄일자  nvarchar(8) ='',
  @개편사유  nvarchar(500) = ''
  as
   set nocount on
   
   DECLARE @ErrorMessage	AS  VARCHAR(500); 

   begin tran 

  -- select distinct 재직구분, 재직구분명 from  사원마스터v 

       -- 폐쇄일자 체크
	   if ( isdate(@폐쇄일자)=0 or @폐쇄일자='99991231')
	    begin
		    Raiserror(' 폐쇄일자가 정확하지 않습니다.  확인하세요!' ,16, -1, '', '', '')
	        return -1 
		end
  
    --  과거일자와 현재일자만 입력 가능하게 해주세요.    (미래일자로 폐쇄시 안내문구 후 저장안되게)
       if (@폐쇄일자 > convert(varchar(8),getdate(),112))
	    begin
		    Raiserror(' 폐쇄일자는 현재와 과거일자로만 적용됩니다.  확인하세요!' ,16, -1, '', '', '')
	        return -1 
		end
		 -- 해당점포 하위에 살아있는 점포가 있으면,  처리불가
	   if exists(select 'x' from 점포마스터v a(nolock)
	                   inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
				 where isnull(a.폐쇄일자,'') in ('99991231','') 
		) begin
		    Raiserror('해당조직 하위에 폐쇄안된 조직이 존재합니다. (조직 폐쇄처리 후 진행 하세요)!' ,16, -1, '', '', '')
	        return -1 
		end

       -- 해당점포 하위에 위촉사원이 있으면,  처리불가
	   if exists(select 'x' from 사원마스터v a(nolock)
	                   inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
				 where a.재직구분 in ('100','001','003','102')   -- 후보자 포함..
		) begin 
		    Raiserror('해당조직 하위에 위촉/재직(후보자포함)사원이 존재합니다. (해촉이나 조직이동후 폐쇄처리 하세요)!' ,16, -1, '', '', '')
	        return -1 
		end
		 


	   if (isdate(@폐쇄일자)=1) begin
	     if (@폐쇄일자 = '99991231') begin -- 다시 폐쇄에서 => 정상으로 
				 update a set 폐쇄일자 = @폐쇄일자, 최종개편사유 = @개편사유,
							사용여부 = 'T', 화면표시여부 ='T'
				 from 점포마스터 a 
				 where 점포코드 = @점포코드 
		 end
	   else
	     begin
			   update a set 폐쇄일자 = @폐쇄일자, 최종개편사유 = @개편사유,
							사용여부 = 'F', 화면표시여부 ='F'
				 from 점포마스터 a 
				 where 점포코드 = @점포코드 
         end

	   update a
		  set --a.종료년월 = left(@폐쇄일자,6),   -- 임시...막아놓을것..
		      a.개편사유 = @개편사유
	     from 점포변경이력 a
		where a.점포코드 = @점포코드
		  and a.일련번호 = ( select max(일련번호) from 점포변경이력 b
							  where b.점포코드 = a.점포코드)
      end 
	  if @@ERROR > 0 begin
		 rollback tran
		 SET @ErrorMessage = ERROR_MESSAGE()
		 Raiserror(@ErrorMessage ,16, -1, '', '', '')
	     return -1 
	  end
	  else begin
		 COMMIT TRAN
	  end
  

