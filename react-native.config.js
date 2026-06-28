module.exports = {
  dependency: {
    platforms: {
      android: {
        sourceDir: './android',
        packageImportPath: 'import com.walkme.RNWalkMeSdkPackage;',
        packageInstance: 'new RNWalkMeSdkPackage()',
      },
      ios: {
        podspecPath: './react-native-walkme-sdk.podspec',
      },
    },
  },
};
