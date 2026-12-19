import React, {useEffect, useState} from 'react';
import {Linking, Pressable, Text} from 'react-native';
import SplashScreen from 'react-native-splash-screen';

export default function App() {
  const [taps, setTaps] = useState(0);

  useEffect(() => {
    // Reproduce a second show from JS after native startup. The test sends
    // a link when it has seen the dialog, so no timer controls the result.
    SplashScreen.show();
    const subscription = Linking.addEventListener('url', ({url}) => {
      if (url === 'rnss://ready') {
        SplashScreen.hide();
      }
    });
    return () => subscription.remove();
  }, []);

  return (
    <Pressable
      accessibilityLabel={`Taps ${taps}`}
      style={{flex: 1, alignItems: 'center', justifyContent: 'center'}}
      onPress={() => setTaps(count => count + 1)}>
      <Text>Home · {taps}</Text>
    </Pressable>
  );
}
