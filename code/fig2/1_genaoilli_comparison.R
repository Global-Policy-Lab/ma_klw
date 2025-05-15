library(tidyverse)
library(patchwork)

theme_set(theme_classic())

db      <- file.path("~/Library/CloudStorage/Dropbox/gdp-temp/ma_rep/")
code    <- file.path("~/Documents/GitHub/ma_klw/")
dir.out <- file.path(code, "/outputs/")
setwd(db)

# 0. Load data ------------------------------------------------------------

df <- read_csv('DOSE replication files/Data/fig7_plotdata.csv') %>% 
  mutate(Country = if_else(GID_0== "UZB", "UZB", "Other")) %>% 
  mutate(diff = 100*(grp_pc_ppp_2005 - gennaioli2014) / gennaioli2014) 

# 1. Compare UZB values ---------------------------------------------------

df %>% 
  filter(Country == "UZB") %>% 
  ggplot() + geom_histogram(aes(x = diff))

df %>% 
  filter(GID_0 == "UZB", !is.na(gennaioli2014)) %>% 
  mutate(year = as.factor(year)) %>% 
  ggplot() + 
  geom_point(aes(x = grp_pc_ppp_2005, y = gennaioli2014, color= year)) + 
  geom_abline()

# 1.1 plot fig7a -----------------------------------------------------------

p1 <- ggplot(df)+ 
  geom_point(aes(x = grp_pc_ppp_2005, y = gennaioli2014), color = 'orange', 
             alpha = .5)+
  coord_fixed() + 
  geom_abline(linetype = 'dashed', color = 'black') +
  xlab("DOSE GRP_PC (2005-PPP-USD)") + 
  ylab("G2014 GRP per capita (2005-PPP-USD)") + 
  geom_rect(xmin = 0, xmax = 60000, ymin = 0, ymax = 60000, 
            fill = "transparent", color = 'red')+
  theme(text = element_text(size=15))
p1

# 1.2 Percent diff between Genaoilli and Dose v2 ---------------------------

p2 <- df %>% 
  ggplot(aes(x = diff)) + 
  stat_ecdf(aes(color = Country))+
  xlab("% diff DOSEv2 and Gennaioli 2014") +    
  theme(legend.position=c(.8,.6), text = element_text(size=15))
p2

# 1.3 Time series for UZB --------------------------------------------------

p3 <- df %>% 
  filter(GID_0 == "UZB") %>% 
  ggplot() + 
  geom_line(aes(x = year, y = grp_pc_ppp_2005)) +
  geom_point(aes(x = year, y = gennaioli2014), color = 'red') + 
  facet_wrap(~region) + 
  xlab("Year") + 
  ylab("GRP Estimate")+
  theme(text = element_text(size=15))+
  scale_x_continuous(breaks = c(1995, 2005, 2015)) +
  scale_y_continuous(breaks = c(0, 20000, 40000))
p3

# 1.4 Combined plot of 1.1-1.3 --------------------------------------------

p1 + plot_spacer() + p2 + plot_spacer() + p3 + 
  plot_layout(widths = c(1, 0.1, 0.6,0.1, 1)) +
  plot_annotation(tag_levels = "a")
