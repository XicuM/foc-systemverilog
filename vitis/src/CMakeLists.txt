add_executable(app_can main.cpp)
add_executable(app_eth main.cpp)

# CAN communication module
target_compile_definitions(app_can PRIVATE USE_CAN)
target_sources(app_can PRIVATE modules/can_comm/can_comm.cpp)
target_include_directories(app_can PRIVATE common modules/can_comm)

# Ethernet communication module
target_compile_definitions(app_eth PRIVATE USE_ETH)
target_sources(app_eth PRIVATE modules/eth_comm/eth_comm.cpp)
target_include_directories(app_eth PRIVATE common modules/eth_comm)