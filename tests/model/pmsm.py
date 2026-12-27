class PMSM:

    def __init__(self, name: str, rated_power: float, rated_voltage: float, rated_speed: float):
        """
        Initialize the PMSM model with basic parameters.

        :param name: Name of the motor
        :param rated_power: Rated power in kW
        :param rated_voltage: Rated voltage in V
        :param rated_speed: Rated speed in RPM
        """
        self.name = name
        self.rated_power = rated_power
        self.rated_voltage = rated_voltage
        self.rated_speed = rated_speed

    def get_parameters(self):
        """
        Get the parameters of the PMSM.

        :return: Dictionary of motor parameters
        """
        return {
            "name": self.name,
            "rated_power": self.rated_power,
            "rated_voltage": self.rated_voltage,
            "rated_speed": self.rated_speed,
        }
