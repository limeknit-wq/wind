
CREATE view [dbo].[점포_직무담당연락처v] as 
select a.*,b.직상점포코드
  from 점포_직무담당연락처 a
  inner join 점포마스터v b on a.점포코드 = b.점포코드 
