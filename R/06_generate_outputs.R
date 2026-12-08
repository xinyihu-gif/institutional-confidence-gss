library(ggplot2)
margins$institution <- factor(margins$institution,levels=c("bus","labor"),
 labels=c("Major companies","Organized labor"))
margins$class_group <- factor(margins$class_group,levels=c("Lower/working","Middle/upper"))
fig <- ggplot(margins,aes(x=as.integer(year),y=100*probability,
  color=class_group,linetype=class_group,shape=class_group,group=class_group))+
 geom_line(linewidth=.65)+geom_point(size=2.2)+
 geom_errorbar(aes(ymin=100*lwr,ymax=100*upr),width=.12,linewidth=.45)+
 facet_wrap(~institution,nrow=1)+scale_x_continuous(breaks=c(2018,2022,2024))+
 scale_color_manual(values=c("Lower/working"="#8D3B35","Middle/upper"="#286478"))+
 scale_linetype_manual(values=c("Lower/working"="solid","Middle/upper"="dashed"))+
 scale_shape_manual(values=c("Lower/working"=16,"Middle/upper"=17))+
 labs(x="Survey year",y="Adjusted low confidence (%)",color="Self-identified class",
   linetype="Self-identified class",shape="Self-identified class")+
 theme_minimal(base_size=10)+theme(panel.grid.minor=element_blank(),
   legend.position="bottom",strip.text=element_text(face="bold"))
ggsave("figures/adjusted_probabilities.pdf",fig,width=6.8,height=3.05)
ggsave("figures/adjusted_probabilities.png",fig,width=6.8,height=3.05,dpi=300)
tri <- reshape(descriptive[,c("institution","year","class_group","great_deal","only_some","hardly_any")],
 varying=c("great_deal","only_some","hardly_any"),v.names="percent",timevar="response",
 times=c("Great deal","Only some","Hardly any"),direction="long")
tri$institution <- factor(tri$institution,levels=c("bus","labor"),
 labels=c("Major companies","Organized labor"))
f2 <- ggplot(tri,aes(year,percent,fill=response))+geom_col(width=.72)+
 facet_grid(institution~class_group)+
 scale_fill_manual(values=c("Great deal"="#3F8293","Only some"="#B9BEC1","Hardly any"="#A9554B"))+
 labs(x="Survey year",y="Weighted percentage",fill="Confidence")+
 theme_minimal(base_size=9)+theme(legend.position="bottom")
ggsave("figures/three_category_distributions.pdf",f2,width=6.8,height=4.2)
ggsave("figures/three_category_distributions.png",f2,width=6.8,height=4.2,dpi=300)
